import assert from "node:assert/strict";
import { execFileSync, spawn } from "node:child_process";
import { once } from "node:events";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import test from "node:test";

test("a killed generation resumes once and survives another reopen", { timeout: 30000 }, async t => {
  const dir = mkdtempSync(join(tmpdir(), "pi-durable-test-"));
  t.after(() => rmSync(dir, { recursive: true, force: true }));
  const options = {
    cwd: import.meta.dirname,
    env: { ...process.env, XDG_STATE_HOME: dir, PI_LAB_SESSION: "recovery" },
    encoding: "utf8",
    timeout: 15000,
  };
  const child = spawn(process.execPath, ["playground.js", "demo", "ask", "persist me"], options);
  const closed = once(child, "close");
  const [output] = await once(child.stdout, "data");
  child.kill("SIGKILL");
  assert.match(output.toString(), /Demo generation started/);
  assert.equal((await closed)[1], "SIGKILL");
  const run = action => execFileSync(process.execPath, ["playground.js", "demo", action], options);
  assert.match(run("resume"), /Demo complete/);
  const history = run("history");
  assert.equal(history.match(/user> persist me/g)?.length, 1);
  assert.equal(history.match(/assistant> Demo complete/g)?.length, 1);
  assert.equal(run("resume"), history);
});
