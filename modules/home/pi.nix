{ config, lib, osConfig, pkgs, ... }:

let
  inherit (import ../development/local-models.nix) models imageModels tailnetUrl;
  image = imageModels.qwen-image;
  agentDir = config.programs.pi-coding-agent.configDir;
  isPythia = osConfig.networking.hostName == "pythia";
  endpoint =
    if isPythia
    then "http://127.0.0.1"
    else tailnetUrl;
  provider = _: model: {
    api = "openai-completions";
    baseUrl = "${endpoint}:${toString model.port}/v1";
    apiKey = "local";
    compat = {
      supportsStore = false;
      supportsDeveloperRole = false;
      maxTokensField = "max_tokens";
    };
    models = [ (model.pi // {
      inherit (model) id contextWindow maxTokens;
    }) ];
  };
in
{
  programs.pi-coding-agent = {
    enable = true;
    # Allow Pi to save interactive preferences alongside declared settings.
    mutableSettings = true;

    extraPackages = [
      pkgs.nodejs_24
      pkgs.libnotify
    ];

    models.providers = lib.mapAttrs provider models;

    settings = {
      theme = "system";
      packages = [
        "npm:pi-diff-review@0.1.31"
        "npm:pi-desktop-notifications@0.1.1"
        "npm:pi-subagents@0.90.0"
        "npm:pi-powerline-footer@0.22.0"
      ];
      defaultProvider = "loom-qwen";
      defaultModel = models.loom-qwen.id;
    };
  };

  # Image inference uses the Images API, separate from Pi's chat model picker.
  home.file."${agentDir}/extensions/qwen-image.ts".text = ''
    import type { ExtensionAPI } from "@earendil-works/pi-coding-agent";
    import { Type } from "typebox";
    import { randomUUID } from "node:crypto";
    import { writeFile } from "node:fs/promises";
    import { join } from "node:path";

    const url = "${endpoint}:${toString image.port}/v1/images/generations";
    async function generate(prompt: string, size: number, cwd: string, signal?: AbortSignal) {
      if (!prompt.trim()) throw new Error("Usage: /qwen-image [size] <prompt>");
      const response = await fetch(url, {
        method: "POST",
        headers: { "Content-Type": "application/json" },
        body: JSON.stringify({ model: "${image.id}", prompt, size: size + "x" + size }),
        signal,
      });
      if (!response.ok) throw new Error("Qwen Image HTTP " + response.status + ": " + (await response.text()).slice(0, 500));
      const data = (await response.json()).data?.[0]?.b64_json;
      if (!data) throw new Error("Qwen Image returned no image");
      const path = join(cwd, "qwen-" + randomUUID() + ".png");
      await writeFile(path, Buffer.from(data, "base64"), { flag: "wx" });
      return path;
    }

    export default function (pi: ExtensionAPI) {
      pi.registerTool({
        name: "generate_image",
        label: "Qwen Image 2.1",
        description: "Generate an image with Qwen Image 2.1 on Pythia when requested. Saves a PNG in the working directory. May take several minutes.",
        parameters: Type.Object({
          prompt: Type.String({ minLength: 1 }),
          size: Type.Optional(Type.Integer({ minimum: 256, maximum: 1024, multipleOf: 32, description: "Square side in pixels, default 1024" })),
        }),
        async execute(_id, { prompt, size }, signal, _update, ctx) {
          const path = await generate(prompt, size ?? 1024, ctx.cwd, signal);
          return { content: [{ type: "text", text: "Saved " + path }], details: { path } };
        },
      });
      pi.registerCommand("qwen-image", {
        description: "Generate a PNG on Pythia: /qwen-image [256|512|768|1024] <prompt>",
        async handler(args, ctx) {
          const match = args.trim().match(/^(256|512|768|1024)\s+/);
          const prompt = args.trim().slice(match?.[0].length ?? 0);
          if (!prompt) return ctx.ui.notify("Usage: /qwen-image [size] <prompt>", "warning");
          ctx.ui.notify("Generating with Qwen Image 2.1…", "info");
          const path = await generate(prompt, Number(match?.[1] ?? 1024), ctx.cwd, ctx.signal);
          ctx.ui.notify("Saved " + path, "info");
        },
      });
    }
  '';
}
