# Time de Agentes Local

Chat web para rodar no próprio computador, com um coordenador e especialistas em conhecimento, escrita, dados, código e suporte. Usa Qwen3 4B pelo Ollama. Depois de baixar o modelo, as conversas são processadas localmente, sem API paga ou hospedagem em nuvem.

## Requisitos de espaço e desempenho

O modelo `qwen3:4b` ocupa aproximadamente 2,5 GB. Reserve cerca de 7 GB para o Ollama e o modelo, além do espaço usado pelo próprio Windows. A velocidade depende da memória e do processador. O app limita o contexto a 8 mil tokens e a resposta a 700 tokens para reduzir o uso de memória.

## Preparar uma vez

1. Instale o [Ollama oficial para Windows](https://ollama.com/download/windows). O aplicativo roda localmente e disponibiliza a API em `http://localhost:11434`.
2. Abra o Ollama e depois abra o PowerShell.
3. Baixe o modelo local:

   ```powershell
   ollama pull qwen3:4b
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
- `public/`: interface do chat.
- `Iniciar-Time-de-Agentes.bat`: atalho para abrir o app.

## Fontes oficiais

- [Ollama para Windows](https://github.com/ollama/ollama/blob/main/docs/windows.mdx)
- [Ollama API de chat](https://docs.ollama.com/api/chat)
- [Qwen3 no Ollama (variantes e tamanho)](https://ollama.com/library/qwen3)
