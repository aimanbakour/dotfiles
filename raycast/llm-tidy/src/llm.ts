import { Clipboard, getSelectedText } from "@raycast/api";
import { spawn } from "node:child_process";
import os from "node:os";
import path from "node:path";

export interface Preferences {
  model?: string;
  llmPath?: string;
}

export const TIDY_SYSTEM_PROMPT =
  "Tidy up this text so it reads clearly and naturally. Fix spelling, grammar, and punctuation, remove filler, and improve flow while preserving the original meaning, tone, and formatting. Always respond in the same language as the input text. Return ONLY the rewritten text with no commentary or quotes.";

export const SUMMARIZE_SYSTEM_PROMPT =
  "Summarize this text into 3-5 concise, scannable markdown bullet points capturing the key facts, decisions, or takeaways. Always respond in the same language as the input text. Return ONLY the bullet points with no intro or outro.";

export async function readInputText(): Promise<{ text: string | null; kind: "selection" | "clipboard" | "empty" }> {
  try {
    const selected = await getSelectedText();
    if (selected.trim()) {
      return { text: selected, kind: "selection" };
    }
  } catch {
    // No text selected or app doesn't expose selection; fall back to clipboard
  }

  try {
    const clip = await Clipboard.readText();
    if (clip?.trim()) {
      return { text: clip, kind: "clipboard" };
    }
  } catch {
    // Clipboard empty or non-text
  }

  return { text: null, kind: "empty" };
}

export function runLlm(input: string, systemPrompt: string, prefs: Preferences): Promise<string> {
  return new Promise((resolve, reject) => {
    const bin = prefs.llmPath?.trim()
      ? prefs.llmPath.trim().replace(/^~/, os.homedir())
      : path.join(os.homedir(), ".local", "bin", "llm");

    const args: string[] = [];
    if (prefs.model?.trim()) {
      args.push(`--model=${prefs.model.trim()}`);
    }
    args.push("-n", "-R", "-s", systemPrompt);

    const child = spawn(bin, args, {
      env: { ...process.env, HOME: os.homedir() },
    });

    let stdout = "";
    let stderr = "";

    child.stdout.on("data", (chunk: Buffer) => {
      stdout += chunk.toString();
    });
    child.stderr.on("data", (chunk: Buffer) => {
      stderr += chunk.toString();
    });
    child.on("error", (err) => {
      reject(new Error(`Could not launch ${bin}: ${err.message}`));
    });
    child.on("close", (code) => {
      if (code !== 0) {
        reject(new Error(stderr.trim().replace(/^Error:\s*/, "") || `llm exited with code ${code}`));
        return;
      }
      const trimmed = stdout.trim();
      if (!trimmed) {
        reject(new Error("Empty response from llm"));
        return;
      }
      resolve(trimmed);
    });

    child.stdin.write(input);
    child.stdin.end();
  });
}
