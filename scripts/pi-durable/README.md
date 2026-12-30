# Pi Durable playground

Use Node 24 from the workstation config. From this directory, install with
`npm ci --ignore-scripts` on a fresh checkout. Run `npm test` for an offline
crash-recovery test using a temporary database.

## Try a restart

```sh
npm start -- demo ask "Remember this prompt"
# Press Ctrl-C when generation begins, within five seconds.
npm start -- demo resume
npm start -- demo history
```

The demo uses a scripted model. Resume retries the interrupted generation
from persisted conversation state. Running resume again shows the recent
history without submitting another question.

## Try Pythia

```sh
npm start -- loom-nano ask "Remember that my test word is violet."
npm start -- loom-nano ask "What was my test word?"
npm start -- loom-nano history
```

Use `llama-nano` or `loom-qwen` instead when that service is running and
Home Manager has installed the corresponding provider in `~/.pi/agent/models.json`.
Only the model endpoint runs remotely. The SQLite database lives on the
machine running this script.

Each provider has a separate conversation in
`$XDG_STATE_HOME/pi-durable-lab` (default `~/.local/state/pi-durable-lab`).
Set `export PI_LAB_SESSION=experiment2` for a fresh conversation. Use one
writer per conversation. History shows up to 20 recent entries. Prompts
and responses are stored in plaintext. The lab registers no shell or file
tools, runs no daemon, and leaves normal Pi sessions alone.
