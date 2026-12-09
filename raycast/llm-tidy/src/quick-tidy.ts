import { Clipboard, Toast, getPreferenceValues, showToast } from "@raycast/api";
import { Preferences, TIDY_SYSTEM_PROMPT, readInputText, runLlm } from "./llm";

export default async function Command() {
  const prefs = getPreferenceValues<Preferences>();
  const { text } = await readInputText();

  if (!text?.trim()) {
    await showToast({ style: Toast.Style.Failure, title: "No text selected or in clipboard" });
    return;
  }

  const toast = await showToast({
    style: Toast.Style.Animated,
    title: "Tidying…",
    message: prefs.model?.trim() || "default model",
  });

  try {
    const result = await runLlm(text, TIDY_SYSTEM_PROMPT, prefs);
    await toast.hide();
    await Clipboard.paste(result);
  } catch (err) {
    toast.style = Toast.Style.Failure;
    toast.title = "LLM failed";
    toast.message = err instanceof Error ? err.message : String(err);
  }
}
