# Instalação — Time de Agentes Local v1.0.0

Guia do pacote instalável para Windows. Sem preço e sem venda nesta versão: o pacote existe para ser testado primeiro.

## O que é

Um chat que roda no seu próprio computador: um coordenador mais especialistas em conhecimento, escrita, dados, código e suporte. Usa o modelo Qwen3 0.6B pelo Ollama, instalado no seu computador. Depois de baixar o modelo, as conversas são processadas localmente: sem API paga, sem nuvem, sem conta.

## Requisitos

- Windows 10 ou 11 (64 bits)
- Cerca de 2 GB livres em disco (o modelo ocupa aproximadamente 0,5 GB)
- 4 GB de RAM no mínimo — feche outros aplicativos antes de conversar
- Internet na primeira instalação (para baixar o Ollama e o modelo)

## Instalação rápida (recomendado)

1. Baixe o ZIP do repositório (botão verde **Code → Download ZIP** no GitHub, ou o botão **Baixar aplicativo** da página de apresentação).
2. Extraia o ZIP para uma pasta, por exemplo `C:\Time-de-Agentes`.
3. Dê dois cliques em `Instalar-Time-de-Agentes.bat` e siga as mensagens na tela.

O instalador, em ordem:

1. Confere o espaço livre em disco (mínimo 2 GB).
2. Confere o Python 3.8+ — se faltar, abre o site oficial para baixar e para por aí.
3. Confere o Ollama — se faltar, baixa o instalador oficial e instala.
4. Garante que o Ollama está rodando.
5. Baixa o modelo `qwen3:0.6b` (só na primeira vez).
6. Cria o atalho **Time de Agentes** na Área de Trabalho.
7. Inicia o aplicativo e abre o navegador em `http://127.0.0.1:8000`.

Depois disso, para abrir o aplicativo, use o atalho **Time de Agentes** da Área de Trabalho. Pode rodar o instalador de novo sem problema: os passos já concluídos são pulados.

## Escritório 3D

O pacote inclui o Escritório 3D dos Agentes: a Muse na mesa de gerente e os agentes nas suas estações, cada um com a tarefa atual e o progresso. Para abrir, com o aplicativo rodando, clique em **Ver escritório 3D** no chat ou acesse `http://127.0.0.1:8000/escritorio-3d.html` no navegador.

O escritório 3D é uma **visualização**: os botões de tarefa e reunião lá dentro são simulados e ainda não controlam os agentes de verdade.

## Instalação manual (alternativa)

Se preferir fazer passo a passo, o guia está no [README.md](README.md) (seção "Instalação manual").

## O que está incluído

- `app.py` — servidor local (só usa a biblioteca padrão do Python) e conexão com o Ollama.
- `public/` — interface do chat (escolha de especialista, respostas em partes) e o escritório 3D do time (`public/escritorio-3d.html`).
- `Instalar-Time-de-Agentes.bat` + `Instalar-Time-de-Agentes.ps1` — instalador v1.0.0.
- `Iniciar-Time-de-Agentes.bat` — atalho para abrir o aplicativo depois de instalado.
- `portfolio/` — página de apresentação do projeto.
- `INSTALACAO.md` — este guia. `README.md` — visão geral. `PLANO.md` — plano do MVP. `CHANGELOG.md` — histórico de versões.

## Limites honestos (leia antes de usar)

- O modelo pode errar. Para fatos atuais, consulte fontes recentes.
- Esta versão **não pesquisa na web**, não executa código e não acessa contas.
- Respostas curtas (limite de 128 tokens) e contexto pequeno (1,5 mil tokens).
- O servidor aceita conexões só deste computador (`127.0.0.1`).
- As conversas **não são salvas**: o histórico fica só na memória da aba aberta.
- Os especialistas são papéis do coordenador usando uma chamada por mensagem; não são cinco modelos distintos.
- O escritório 3D é uma visualização: os botões de tarefa e reunião são simulados e ainda não controlam os agentes de verdade.
- A primeira abertura pode levar até 1 minuto para aquecer o modelo.
- O aplicativo não cobra por mensagem, mas usa energia, memória e processador do computador.

## Solução de problemas

| Sintoma | O que fazer |
|---|---|
| Instalador diz que o Python não foi encontrado | Instale o Python 3 pelo site oficial (marque a opção **Add Python to PATH** durante a instalação) e rode o instalador de novo. |
| Instalador não encontra o Ollama depois de instalar | Feche e reabra o instalador. Se persistir, instale o Ollama manualmente pelo site oficial e rode o instalador de novo. |
| "Não consegui falar com o Ollama" | Abra o aplicativo Ollama (ícone na bandeja do Windows) e aguarde ele iniciar; depois rode o instalador de novo. |
| Download do modelo trava ou falha | Confira a internet e rode o instalador de novo — o download continua de onde parou. |
| "Modelo não está instalado" ao conversar | Rode o instalador de novo; ele baixa o modelo. |
| Página abre mas o botão Enviar fica desativado | Aguarde até 1 minuto (aquecimento do modelo) e recarregue a página. |
| Porta 8000 já em uso | Feche o outro programa que usa a porta, ou inicie com outra porta: no terminal, `set AGENT_APP_PORT=8001` e depois `python app.py`. |
| PC com 4 GB de RAM lento | Feche o navegador e outros aplicativos antes de conversar. |

## Desinstalação

1. Feche o aplicativo (feche a janela preta do servidor).
2. Apague a pasta do aplicativo e o atalho **Time de Agentes** da Área de Trabalho.
3. Opcional: remover o modelo com `ollama rm qwen3:0.6b` no terminal.
4. Opcional: desinstalar o Ollama e o Python pelo **Painel de Controle → Programas**.

Nada é enviado para nenhum servidor durante o uso: o aplicativo e o modelo rodam neste computador.

## Versão

**v1.0.0** — veja o [CHANGELOG.md](CHANGELOG.md).
