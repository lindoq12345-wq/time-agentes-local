const form = document.querySelector("#chat-form");
const messageInput = document.querySelector("#message");
const sendButton = document.querySelector("#send");
const conversation = document.querySelector("#conversation");
const statusMessage = document.querySelector("#status-message");
const connectionState = document.querySelector("#connection-state");
const chips = [...document.querySelectorAll(".agent-chip")];
let specialist = "auto";
let history = [];

function addMessage(text, kind, label) {
  const node = document.createElement("div");
  node.className = `message ${kind}`;
  if (label) {
    const caption = document.createElement("div");
    caption.className = "message-label";
    caption.textContent = label;
    node.append(caption);
  }
  const content = document.createElement("div");
  content.textContent = text;
  node.append(content);
  conversation.append(node);
  conversation.scrollTop = conversation.scrollHeight;
  return node;
}

async function checkConnection() {
  try {
    const response = await fetch("/api/health");
    const result = await response.json();
    if (result.model_ready) {
      connectionState.textContent = `Conectado ao modelo local ${result.model}. Pode começar.`;
    } else {
      connectionState.textContent = result.message;
    }
  } catch {
    connectionState.textContent = "Inicie o Ollama e recarregue esta página.";
  }
}

for (const chip of chips) {
  chip.addEventListener("click", () => {
    specialist = chip.dataset.specialist || "auto";
    for (const other of chips) {
      const selected = other === chip;
      other.classList.toggle("selected", selected);
      other.setAttribute("aria-pressed", String(selected));
    }
    messageInput.focus();
  });
}

form.addEventListener("submit", async (event) => {
  event.preventDefault();
  const message = messageInput.value.trim();
  if (!message || sendButton.disabled) return;

  document.querySelector("#welcome")?.remove();
  addMessage(message, "user");
  messageInput.value = "";
  sendButton.disabled = true;
  sendButton.querySelector("span:first-child").textContent = "Pensando…";
  statusMessage.textContent = "O coordenador está chamando o especialista local…";

  try {
    const response = await fetch("/api/chat", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ message, specialist, history })
    });
    const result = await response.json();
    if (!response.ok) throw new Error(result.error || "O pedido não foi concluído.");
    addMessage(result.answer, "agent", "Time de agentes · " + result.model);
    history = [...history, { role: "user", content: message }, { role: "assistant", content: result.answer }].slice(-8);
    statusMessage.textContent = "Resposta pronta no seu computador. A conversa não é salva ao fechar esta aba.";
  } catch (error) {
    const message = error instanceof Error ? error.message : "Algo deu errado. Tente novamente.";
    addMessage(message, "agent error", "Aviso");
    statusMessage.textContent = "Confira se o Ollama está aberto e o modelo foi baixado.";
  } finally {
    sendButton.disabled = false;
    sendButton.querySelector("span:first-child").textContent = "Enviar";
    messageInput.focus();
  }
});

checkConnection();
