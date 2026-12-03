// Shows Claude and Antigravity (agy) plan limits. No dependencies.
//
// Reads Claude Code's login from the macOS Keychain and sends it only to
// api.anthropic.com. It never refreshes or writes the login: when the token has
// expired, using Claude Code renews it.

import { execFile } from "node:child_process";
import { homedir } from "node:os";
import { promisify } from "node:util";

const run = promisify(execFile);
const paint = (code, text) => `\x1b[${code}m${text}\x1b[0m`;

async function claudeLimits() {
  let login;
  try {
    const { stdout } = await run("security", ["find-generic-password", "-s", "Claude Code-credentials", "-w"]);
    login = JSON.parse(stdout).claudeAiOauth;
  } catch {
    // The original error could quote the credentials, so it is dropped.
  }
  if (!login?.accessToken) throw new Error("No Claude Code login found in the Keychain");

  const res = await fetch("https://api.anthropic.com/api/oauth/usage", {
    headers: { Authorization: `Bearer ${login.accessToken}`, "anthropic-beta": "oauth-2025-04-20" },
    signal: AbortSignal.timeout(10_000),
  });
  if (res.status === 401) throw new Error("Login expired: use Claude Code once to renew it");
  if (res.status === 429) throw new Error("Rate limited: try again in a minute");
  if (!res.ok) throw new Error(`Anthropic returned status ${res.status}`);

  const names = { session: "5-hour", weekly_all: "Weekly" };
  const { limits } = await res.json();
  return (limits ?? [])
    .filter((l) => l.percent != null)
    .map((l) => ({
      name: names[l.kind] ?? `Weekly ${l.scope?.model?.display_name ?? l.scope?.surface ?? l.kind}`,
      used: l.percent,
      reset: l.resets_at,
    }));
}

async function agyLimits() {
  let stdout;
  try {
    const call = run("agy", ["--print", "/usage", "--print-timeout", "20s", "--output-format", "json"], {
      timeout: 30_000,
      env: {
        ...process.env,
        PATH: `${homedir()}/.local/bin:${process.env.PATH}`,
        AGY_CLI_DISABLE_AUTO_UPDATE: "true",
      },
    });
    call.child.stdin.end();
    ({ stdout } = await call);
  } catch (err) {
    if (err.code === "ENOENT") throw new Error("agy not found");
    throw new Error(err.killed ? "agy timed out" : err.stderr?.trim() || "agy failed");
  }
  const groups = JSON.parse(stdout).command?.data?.groups;
  if (!groups) throw new Error("agy returned no usage data");
  const windows = { "5h": "5-hour", weekly: "Weekly" };
  return groups.flatMap((g) =>
    g.buckets.map((b) => ({
      name: `${g.name.replace(/ models$/i, "")} ${windows[b.window] ?? b.window}`,
      used: Math.round((1 - b.remaining_fraction) * 100), // agy reports what's left
      reset: b.reset_time,
    })),
  );
}

function resetsIn(reset) {
  const mins = Math.ceil((Date.parse(reset) - Date.now()) / 60_000);
  if (!(mins > 0)) return ""; // agy sends 1970 for a window that hasn't started
  const [d, h, m] = [Math.floor(mins / 1440), Math.floor(mins / 60) % 24, mins % 60];
  return `resets in ${d ? `${d}d ${h}h` : h ? `${h}h ${m}m` : `${m}m`}`;
}

function row({ name, used, reset }) {
  const filled = Math.min(20, Math.max(0, Math.round(used / 5)));
  const color = used >= 90 ? 31 : used >= 70 ? 33 : 32;
  const bar = paint(color, "█".repeat(filled)) + paint(2, "░".repeat(20 - filled));
  return `  ${name.padEnd(22)} ${bar} ${paint(color, `${Math.round(used)}%`.padStart(4))}  ${paint(2, resetsIn(reset))}`;
}

async function section(title, load) {
  let body;
  try {
    const rows = await load();
    body = rows.length ? rows.map(row).join("\n") : "  No limits reported";
  } catch (err) {
    body = `  ${paint(31, err.message)}`;
  }
  return `${paint("1;36", title)}\n${body}\n`;
}

const interactive = process.stdin.isTTY && process.stdout.isTTY;

// Each section appears as soon as it loads: agy takes about 3s, Claude under 1s.
async function show() {
  const sources = [["Claude", claudeLimits], ["Antigravity", agyLimits]];
  const sections = sources.map(([title]) => `${paint("1;36", title)}\n  ${paint(2, "Loading…")}\n`);
  const draw = () => {
    if (interactive) process.stdout.write("\x1b[2J\x1b[H");
    console.log(`\n${sections.join("\n")}`);
    if (interactive) console.log(paint(2, "% used · r refresh · any other key closes"));
  };

  if (interactive) draw();
  await Promise.all(
    sources.map(async ([title, load], i) => {
      sections[i] = await section(title, load);
      if (interactive) draw();
    }),
  );
  if (!interactive) draw();
}

if (interactive) {
  let loading = true;
  process.stdin.setRawMode(true);
  process.stdin.on("data", async (key) => {
    if (key.toString() !== "r") process.exit(0);
    if (loading) return;
    loading = true;
    await show();
    loading = false;
  });
  await show();
  loading = false;
} else {
  await show();
}
