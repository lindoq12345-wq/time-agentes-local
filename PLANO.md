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

O app local usa uma chamada do Qwen3 4B para cada mensagem, com papéis especializados nas instruções do coordenador. Ele roda pelo Ollama no computador do usuário, guarda o histórico só na memória da aba e não cria conexões para serviços de IA em nuvem.

## Limites deste primeiro corte

Sem pesquisa web, anexos, execução de código ou integração com contas. Qwen3 4B ocupa aproximadamente 2,5 GB; a velocidade depende de CPU e memória. Não há cobrança por inferência, mas há uso de energia e recursos locais.
