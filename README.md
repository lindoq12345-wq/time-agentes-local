# Local Agent Team

Web chat that runs on your own computer: a coordinator plus specialist roles in research, writing, data, code and support. Powered by Qwen3 0.6B via Ollama — chosen to use little memory. Once the model is downloaded, conversations are processed locally: no paid API, no cloud.

🇧🇷 Versão em português abaixo.

# Time de Agentes Local

Chat web para rodar no próprio computador, com um coordenador e especialistas em conhecimento, escrita, dados, código e suporte. Usa Qwen3 0.6B pelo Ollama, escolhido para ocupar menos memória. Depois de baixar o modelo, as conversas são processadas localmente, sem API paga ou hospedagem em nuvem.

Versão atual: **v1.0.0** (veja o [CHANGELOG.md](CHANGELOG.md)).

## Instalação rápida (v1.0.0)

1. Baixe o ZIP do repositório (botão verde **Code → Download ZIP** no GitHub, ou o botão **Baixar aplicativo** da página de apresentação).
2. Extraia o ZIP para uma pasta, por exemplo `C:\Time-de-Agentes`.
3. Dê dois cliques em `Instalar-Time-de-Agentes.bat` e siga as mensagens na tela.

O instalador confere Python e Ollama, baixa o que falta, baixa o modelo `qwen3:0.6b`, cria um atalho na Área de Trabalho e abre o aplicativo no navegador. Depois disso, é só usar o atalho **Time de Agentes**. O pacote inclui também o escritório 3D do time: no chat, clique em **Ver escritório 3D** (ou abra `http://127.0.0.1:8000/escritorio-3d.html`). É uma visualização — os botões de tarefa e reunião são simulados e ainda não controlam os agentes de verdade. O guia completo, com solução de problemas e desinstalação, está em [INSTALACAO.md](INSTALACAO.md).

## Requisitos de espaço e desempenho

O modelo padrão `qwen3:0.6b` ocupa aproximadamente 0,5 GB. Reserve cerca de 2 GB para o Ollama e o modelo, além do espaço usado pelo próprio Windows. Em computadores com 4 GB de RAM, feche outros aplicativos antes de conversar. O app usa contexto de 1,5 mil tokens e limita a resposta a 128 tokens para reduzir a espera e o uso de memória. Ao iniciar, aquece o modelo em segundo plano e mostra o estado na tela; a primeira preparação pode levar até 1 minuto neste computador. As respostas aparecem em partes e o modelo fica carregado por até 10 minutos entre mensagens para evitar recarregamentos repetidos. O modelo 4B original continua disponível, mas precisa de mais memória e pode não rodar bem neste computador.

## Instalação manual (alternativa)

1. Instale o [Ollama oficial para Windows](https://ollama.com/download/windows). O aplicativo roda localmente e disponibiliza a API em `http://localhost:11434`.
2. Abra o Ollama e depois abra o PowerShell.
3. Baixe o modelo local:

   ```powershell
   ollama pull qwen3:0.6b
   ```

4. Aguarde o download terminar. Depois disso, o uso do modelo não depende de uma conta de IA paga.

## Abrir o app

Dê dois cliques em `Iniciar-Time-de-Agentes.bat`. O navegador abrirá em `http://127.0.0.1:8000`. Deixe a janela preta aberta enquanto usar o app; feche-a para encerrar.

Também é possível abrir o terminal nesta pasta e executar:

```powershell
python app.py
```

## Privacidade e limites

- O servidor aceita conexões apenas deste computador (`127.0.0.1`).
- O app não grava as conversas em arquivo ou banco; o histórico fica na memória da aba aberta.
- O modelo processa a conversa localmente pelo serviço Ollama.
- O app não faz busca na web, não executa código e não acessa contas.
- Os especialistas são papéis do coordenador usando uma chamada por mensagem; não são cinco modelos distintos ocupando memória ao mesmo tempo.
- O modelo pode errar. Para fatos atuais, ainda é preciso consultar fontes recentes.
- A inferência não cobra por mensagem, mas usa energia, memória e processador do computador.

## Arquivos

- `app.py`: servidor local e conexão com Ollama.
- `public/`: interface do chat e o escritório 3D do time (`escritorio-3d.html` — visualização incluída no pacote).
- `Instalar-Time-de-Agentes.bat` + `Instalar-Time-de-Agentes.ps1`: instalador v1.0.0.
- `Iniciar-Time-de-Agentes.bat`: atalho para abrir o app.
- `INSTALACAO.md`: guia de instalação, solução de problemas e desinstalação.
- `portfolio/`: página pública de apresentação e botão de download do ZIP do repositório.

## Fontes oficiais

- [Ollama para Windows](https://github.com/ollama/ollama/blob/main/docs/windows.mdx)
- [Ollama API de chat](https://docs.ollama.com/api/chat)
- [Qwen3 no Ollama (variantes e tamanho)](https://ollama.com/library/qwen3)
