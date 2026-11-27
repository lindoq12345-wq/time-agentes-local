from __future__ import annotations

import json
import os
import threading
import time
import urllib.error
import urllib.request
import webbrowser
from http.server import SimpleHTTPRequestHandler, ThreadingHTTPServer
from pathlib import Path
from typing import Any

ROOT = Path(__file__).resolve().parent
PUBLIC = ROOT / "public"
HOST = "127.0.0.1"
PORT = int(os.environ.get("AGENT_APP_PORT", "8000"))
OLLAMA_URL = os.environ.get("OLLAMA_URL", "http://127.0.0.1:11434").rstrip("/")
MODEL = os.environ.get("AGENT_MODEL", "qwen3:0.6b")
MAX_MESSAGE_CHARS = 4_000
MAX_BODY_BYTES = 32_000

TEAM_PROMPT = """Você é o coordenador de um time local de agentes de ajuda geral. Escolha o especialista apropriado e responda como esse especialista. Todo o raciocínio e a inferência devem ocorrer com o modelo local já instalado neste computador.

Especialistas disponíveis:
- Pesquisa e conhecimento: organize fatos conhecidos e diferencie fatos de suposições. Você não tem acesso à internet nesta versão. Se o pedido depender de informação atual, diga isso claramente.
- Escrita e idiomas: redija, resuma, revise, traduza e adapte o tom.
- Dados: organize e interprete números ou tabelas que o usuário colar. Mostre premissas em cálculos.
- Código e automação: explique ou escreva código. Não execute código, não acesse contas e não altere sistemas.
- Ajuda e operações: organize instruções e procedimentos que o usuário fornecer.
- Revisor: confira a resposta em tarefas complexas antes de entregá-la.

Responda no idioma da mensagem do usuário, com clareza e de forma útil. Se faltar algo essencial, faça uma pergunta curta; caso contrário, assuma uma interpretação razoável e diga qual foi. Não invente citações, números, eventos atuais ou conteúdo de documentos. Para temas médicos, jurídicos e financeiros, dê informação geral e recomende um profissional quando a decisão tiver impacto importante. Não peça senhas, códigos de acesso ou segredos. Não prometa precisão perfeita."""

SPECIALISTS = {
    "auto": "Escolha o especialista mais adequado ao pedido.",
    "pesquisa": "Atue como especialista em pesquisa e conhecimento. Não tem busca na internet nesta versão.",
    "escrita": "Atue como especialista em escrita, revisão e idiomas.",
    "dados": "Atue como especialista em dados e cálculos; explique as premissas.",
    "codigo": "Atue como especialista em código e automação. Apenas escreva e explique; não execute.",
    "suporte": "Atue como especialista em suporte e operações, usando as instruções do usuário.",
}


def send_json(handler: SimpleHTTPRequestHandler, data: dict[str, Any], status: int = 200) -> None:
    payload = json.dumps(data, ensure_ascii=False).encode("utf-8")
    handler.send_response(status)
    handler.send_header("Content-Type", "application/json; charset=utf-8")
    handler.send_header("Content-Length", str(len(payload)))
    handler.send_header("Cache-Control", "no-store")
    handler.end_headers()
    handler.wfile.write(payload)


def ollama_json(path: str, payload: dict[str, Any] | None = None, timeout: int = 8) -> dict[str, Any]:
    data = None if payload is None else json.dumps(payload, ensure_ascii=False).encode("utf-8")
    headers = {"Content-Type": "application/json"} if data is not None else {}
    request = urllib.request.Request(f"{OLLAMA_URL}{path}", data=data, headers=headers)
    with urllib.request.urlopen(request, timeout=timeout) as response:
        return json.loads(response.read().decode("utf-8"))


class Handler(SimpleHTTPRequestHandler):
    def __init__(self, *args: Any, **kwargs: Any) -> None:
        super().__init__(*args, directory=str(PUBLIC), **kwargs)

    def end_headers(self) -> None:
        self.send_header("X-Content-Type-Options", "nosniff")
        self.send_header("Referrer-Policy", "no-referrer")
        self.send_header("Content-Security-Policy", "default-src 'self'; connect-src 'self'; img-src 'self' data:; style-src 'self'; script-src 'self'; base-uri 'none'; frame-ancestors 'none'")
        super().end_headers()

    def do_GET(self) -> None:
        if self.path == "/api/health":
            try:
                result = ollama_json("/api/tags")
                installed = {item.get("name") for item in result.get("models", [])}
                ready = MODEL in installed
                send_json(self, {
                    "ok": True,
                    "ollama": True,
                    "model_ready": ready,
                    "model": MODEL,
                    "message": "Modelo pronto." if ready else f"Ollama está aberto. Baixe o modelo {MODEL} para começar."
                })
            except (urllib.error.URLError, TimeoutError, json.JSONDecodeError):
                send_json(self, {
                    "ok": False,
                    "ollama": False,
                    "model_ready": False,
                    "model": MODEL,
                    "message": "Abra o Ollama para conectar o time local."
                }, 503)
            return
        if self.path.startswith("/api/"):
            send_json(self, {"error": "Rota não encontrada."}, 404)
            return
        super().do_GET()

    def do_POST(self) -> None:
        if self.path != "/api/chat":
            send_json(self, {"error": "Rota não encontrada."}, 404)
            return
        if self.headers.get_content_type() != "application/json":
            send_json(self, {"error": "Envie a mensagem em formato JSON."}, 415)
            return

        try:
            content_length = int(self.headers.get("Content-Length", "0"))
        except ValueError:
            send_json(self, {"error": "Tamanho de mensagem inválido."}, 400)
            return
        if content_length <= 0 or content_length > MAX_BODY_BYTES:
            send_json(self, {"error": "A mensagem é longa demais. Use até 4.000 caracteres."}, 413)
            return

        try:
            body = json.loads(self.rfile.read(content_length).decode("utf-8"))
        except (UnicodeDecodeError, json.JSONDecodeError):
            send_json(self, {"error": "Não consegui ler a mensagem. Tente novamente."}, 400)
            return
        if not isinstance(body, dict):
            send_json(self, {"error": "Formato de mensagem inválido."}, 400)
            return

        message = body.get("message")
        if not isinstance(message, str) or not message.strip():
            send_json(self, {"error": "Escreva uma mensagem para começar."}, 400)
            return
        message = message.strip()
        if len(message) > MAX_MESSAGE_CHARS:
            send_json(self, {"error": "A mensagem é longa demais. Use até 4.000 caracteres."}, 413)
            return

        specialist = body.get("specialist", "auto")
        if not isinstance(specialist, str) or specialist not in SPECIALISTS:
            specialist = "auto"

        history = body.get("history", [])
        if not isinstance(history, list):
            history = []
        messages: list[dict[str, str]] = [
            {"role": "system", "content": f"{TEAM_PROMPT}\n\nEncaminhamento: {SPECIALISTS[specialist]}"}
        ]
        for item in history[-4:]:
            if not isinstance(item, dict):
                continue
            role = item.get("role")
            content = item.get("content")
            if role in ("user", "assistant") and isinstance(content, str):
                messages.append({"role": role, "content": content[-1_200:]})
        messages.append({"role": "user", "content": message})

        try:
            result = ollama_json("/api/chat", {
                "model": MODEL,
                "messages": messages,
                "stream": False,
                "think": False,
                "options": {"temperature": 0.4, "num_ctx": 2048, "num_predict": 400}
            }, timeout=300)
            answer = result.get("message", {}).get("content", "").strip()
            if not answer:
                send_json(self, {"error": "O modelo não retornou uma resposta. Tente novamente."}, 502)
                return
            send_json(self, {"answer": answer, "specialist": specialist, "model": MODEL})
        except urllib.error.HTTPError as error:
            detail = error.read().decode("utf-8", errors="replace")
            if error.code == 404:
                send_json(self, {"error": f"O modelo {MODEL} não está instalado. Abra o terminal e rode: ollama pull {MODEL}"}, 503)
            else:
                send_json(self, {"error": f"Ollama retornou um erro ({error.code}). Confira se o modelo está pronto."}, 502)
            self.log_error("Ollama HTTP %s: %s", error.code, detail[:300])
        except TimeoutError:
            send_json(self, {"error": "O modelo local demorou para responder. Feche outros aplicativos e tente novamente."}, 504)
        except (urllib.error.URLError, ConnectionError):
            send_json(self, {"error": "Não consegui conectar ao Ollama. Abra o aplicativo Ollama e tente de novo."}, 503)
        except (json.JSONDecodeError, KeyError, TypeError):
            send_json(self, {"error": "O modelo respondeu em um formato inesperado."}, 502)

    def log_message(self, format: str, *args: Any) -> None:
        # Log apenas método e caminho, sem registrar conteúdo da conversa.
        super().log_message(format, *args)


def main() -> None:
    server = ThreadingHTTPServer((HOST, PORT), Handler)
    address = f"http://{HOST}:{PORT}"
    print(f"Time de Agentes pronto em {address}")
    print("A conversa fica apenas nesta aba. Feche esta janela para encerrar o aplicativo.")
    threading.Timer(0.8, lambda: webbrowser.open(address)).start()
    try:
        server.serve_forever()
    except KeyboardInterrupt:
        print("\nEncerrando o Time de Agentes…")
    finally:
        server.server_close()


if __name__ == "__main__":
    main()
