import { Clipboard, getSelectedText } from "@raycast/api";
import { spawn } from "node:child_process";
import os from "node:os";
import path from "node:path";

export interface Preferences {
  model?: string;
  llmPath?: string;
}

export const TIDY_INSTRUCTION =
  "Improve clarity, grammar, spelling, punctuation, and flow. Keep the original meaning, tone, and register—do not make casual writing overly formal or add information that wasn't there.";

export const SUMMARIZE_INSTRUCTION =
  "Summarize the text into 3-5 concise, scannable markdown bullet points capturing the key points, decisions, or takeaways.";

export function buildPrompt(input: string, instruction: string): string {
  return [
    "You are an editor transforming the text inside <text> tags according to the instructions below.",
    "Return ONLY the resulting text—no preamble, explanation, labels, surrounding quotes, or Markdown code fences.",
    "",
    "Rules:",
    "- Match the language of the input text unless the instructions explicitly ask to translate.",
    "- Preserve factual details, numbers, URLs, file paths, code, and technical terms exactly.",
    "- Preserve the original structure (paragraphs, bullet points, formatting) unless the instructions ask to change it.",
    "",
    "Instructions:",
    instruction,
    "",
    "<text>",
    input,
    "</text>",
  ].join("\n");
}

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

export function runLlm(input: string, instruction: string, prefs: Preferences): Promise<string> {
  return new Promise((resolve, reject) => {
    const bin = prefs.llmPath?.trim()
      ? prefs.llmPath.trim().replace(/^~/, os.homedir())
      : path.join(os.homedir(), ".local", "bin", "llm");

    const args: string[] = [];
    if (prefs.model?.trim()) {
      args.push(`--model=${prefs.model.trim()}`);
    }
    args.push("-n", "-R");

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

    child.stdin.write(buildPrompt(input, instruction));
    child.stdin.end();
  });
}
