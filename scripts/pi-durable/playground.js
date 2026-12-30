import { existsSync, mkdirSync, readFileSync } from "node:fs";
import { homedir } from "node:os";
import { join } from "node:path";
import { BACKGROUND_CONTEXT as context } from "@earendil-works/chord/context";
import { createModels, createProvider, fauxAssistantMessage, fauxProvider } from "@earendil-works/pi-ai";
import { openAICompletionsApi } from "@earendil-works/pi-ai/api/openai-completions.lazy";
import { createRegistry, Harness } from "@earendil-works/pi-durable";
import { openNodeSqliteStorage } from "@earendil-works/pi-durable/storage/sqlite/node";

const [provider, action, ...words] = process.argv.slice(2);
const session = process.env.PI_LAB_SESSION ?? "default";
if (!["demo", "llama-nano", "loom-nano", "loom-qwen"].includes(provider)
    || !["ask", "resume", "history"].includes(action)
    || (action === "ask" ? !words.join(" ").trim() : words.length)
    || !/^[a-zA-Z0-9_-]+$/.test(session)) {
  console.error("Usage: npm start -- <demo|llama-nano|loom-nano|loom-qwen> <ask PROMPT|resume|history>");
  process.exit(2);
}

process.umask(0o077);
const dir = join(process.env.XDG_STATE_HOME || join(homedir(), ".local/state"), "pi-durable-lab");
const database = join(dir, `${provider}-${session}.sqlite`);
if (action !== "ask" && !existsSync(database)) {
  console.log("No saved conversation. Start with ask.");
  process.exit(0);
}
mkdirSync(dir, { recursive: true });
const models = createModels();
let model;
if (provider === "demo") {
  const fake = fauxProvider();
  fake.setResponses([async () => {
    console.log("Demo generation started. You have 5 seconds to press Ctrl-C.");
    await new Promise(resolve => setTimeout(resolve, 5000));
    return fauxAssistantMessage("Demo complete. This answer is saved in SQLite.");
  }]);
  models.setProvider(fake.provider);
  model = fake.getModel();
} else {
  const file = join(homedir(), ".pi/agent/models.json");
  const config = JSON.parse(readFileSync(file, "utf8")).providers[provider];
  if (!config) throw new Error(`Missing ${provider} in ${file}. Apply Home Manager first.`);
  const { baseUrl, api, compat } = config;
  const [spec] = config.models;
  model = {
    reasoning: false, input: ["text"], cost: { input: 0, output: 0, cacheRead: 0, cacheWrite: 0 },
    ...spec, name: spec.id, provider, api, baseUrl, compat,
  };
  models.setProvider(createProvider({
    id: provider, name: provider, baseUrl, models: [model], api: openAICompletionsApi(),
    auth: { apiKey: { name: provider, resolve: async () => ({ auth: { apiKey: "local" } }) } },
  }));
}

const storage = await openNodeSqliteStorage(database);
const harness = await Harness.open(storage, { models, registry: createRegistry(), readOnly: action === "history" }, context);
try {
  const root = await harness.root(context, { agent: { model: { provider: model.provider, modelId: model.id } } });
  if (action === "ask") {
    const submission = await root.submit({ type: "input", content: words.join(" ") }, context);
    const result = await submission.wait(context);
    if (result.status !== "done") {
      console.error("Submission failed", result.reason);
      process.exitCode = 1;
    }
  } else if (action === "resume") {
    harness.resume();
    await root.waitForIdle(context);
  }
  const page = await root.entries({}, action === "ask" ? 1 : 20, undefined, context);
  for (const entry of page.items.reverse()) {
    for (const message of entry.model ?? []) {
      const text = typeof message.content === "string" ? message.content
        : message.content.filter(part => part.type === "text").map(part => part.text).join("");
      if (text || message.errorMessage) console.log(`${message.role}> ${text || message.errorMessage}`);
    }
  }
} finally {
  await harness.close(context);
}
