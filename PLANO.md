# Plano do MVP Local

## Time

- Coordenador geral para decidir qual especialista deve responder.
- Pesquisa e conhecimento (sem conexão de busca nesta versão).
- Escrita e idiomas.
- Dados e cálculos.
- Código e automação (gera instruções, não executa).
- Suporte e operações.
- Revisão de respostas em tarefas complexas.

## Funcionamento

O app local usa uma chamada do Qwen3 0.6B para cada mensagem, com papéis especializados nas instruções do coordenador. Ele roda pelo Ollama no computador do usuário, guarda o histórico só na memória da aba e não cria conexões para serviços de IA em nuvem. A resposta é transmitida em partes e o modelo é aquecido ao abrir o aplicativo para reduzir a espera da primeira pergunta.

## Limites deste primeiro corte

Sem pesquisa web, anexos, execução de código ou integração com contas. Qwen3 0.6B ocupa aproximadamente 0,5 GB; a velocidade e a qualidade dependem de CPU e memória. O primeiro aquecimento pode levar até 1 minuto neste computador; as próximas mensagens começam mais rápido. Não há cobrança por inferência, mas há uso de energia e recursos locais.
