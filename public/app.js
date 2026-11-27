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
  content.className = "message-content";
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
    connectionState.textContent = result.message;
    sendButton.disabled = !result.model_ready || result.model_warming;
    if (!result.model_ready || result.model_warming) window.setTimeout(checkConnection, 2500);
  } catch {
    connectionState.textContent = "Inicie o Ollama e recarregue esta página.";
    sendButton.disabled = true;
    window.setTimeout(checkConnection, 5000);
  }
}

async function readAgentStream(response, output) {
  if (!response.body) throw new Error("Este navegador não conseguiu abrir a resposta em partes.");
  const reader = response.body.getReader();
  const decoder = new TextDecoder();
  let buffer = "";
  let answer = "";
  let model = "";

  function readLine(line) {
    if (!line.trim()) return;
    const event = JSON.parse(line);
    if (event.error) throw new Error(event.error);
    if (typeof event.token === "string") {
      answer += event.token;
      output.parentElement?.classList.remove("pending");
      output.textContent = answer;
      conversation.scrollTop = conversation.scrollHeight;
    }
    if (event.done && typeof event.model === "string") model = event.model;
  }

  while (true) {
    const { value, done } = await reader.read();
    buffer += decoder.decode(value, { stream: !done });
    let lineEnd;
    while ((lineEnd = buffer.indexOf("\n")) !== -1) {
      readLine(buffer.slice(0, lineEnd));
      buffer = buffer.slice(lineEnd + 1);
    }
    if (done) break;
  }
  if (buffer.trim()) readLine(buffer);
  return { answer, model };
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
  sendButton.querySelector("span:first-child").textContent = "Gerando…";
  statusMessage.textContent = "O modelo local está gerando sua resposta; o texto aparece aos poucos.";

  const answerNode = addMessage("Preparando o modelo local…", "agent pending", "Time de agentes · aquecendo");
  try {
    const response = await fetch("/api/chat", {
      method: "POST",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ message, specialist, history })
    });
    if (!response.ok) {
      const result = await response.json();
      throw new Error(result.error || "O pedido não foi concluído.");
    }
    const output = answerNode.lastElementChild;
    const label = answerNode.querySelector(".message-label");
    if (label) label.textContent = "Time de agentes · resposta local";
    const result = await readAgentStream(response, output);
    if (!result.answer) throw new Error("O modelo não retornou texto. Tente novamente.");
    if (label && result.model) label.textContent = "Time de agentes · " + result.model;
    history = [...history, { role: "user", content: message }, { role: "assistant", content: result.answer }].slice(-4);
    statusMessage.textContent = "Resposta pronta no seu computador. A conversa não é salva ao fechar esta aba.";
  } catch (error) {
    const message = error instanceof Error ? error.message : "Algo deu errado. Tente novamente.";
    if (answerNode.lastElementChild?.textContent === "Preparando o modelo local…") answerNode.remove();
    addMessage(message, "agent error", "Aviso");
    statusMessage.textContent = "Confira se o Ollama está aberto e o modelo foi baixado.";
  } finally {
    sendButton.disabled = false;
    sendButton.querySelector("span:first-child").textContent = "Enviar";
    messageInput.focus();
  }
});

checkConnection();
