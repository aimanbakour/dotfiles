import {
  Action,
  ActionPanel,
  Clipboard,
  Detail,
  Icon,
  List,
  Toast,
  closeMainWindow,
  getPreferenceValues,
  showHUD,
  showToast,
  useNavigation,
} from "@raycast/api";
import { useEffect, useMemo, useState } from "react";
import {
  Preferences,
  SUMMARIZE_SYSTEM_PROMPT,
  TIDY_SYSTEM_PROMPT,
  readInputText,
  runLlm,
} from "./llm";

interface PresetAction {
  id: string;
  title: string;
  subtitle: string;
  icon: Icon;
  system: string;
  preview?: boolean;
}

const PRESETS: PresetAction[] = [
  {
    id: "tidy",
    title: "Tidy up",
    subtitle: "Clear, natural writing in the same language",
    icon: Icon.Stars,
    system: TIDY_SYSTEM_PROMPT,
  },
  {
    id: "summarize",
    title: "Summarize",
    subtitle: "3–5 key bullet points in the same language",
    icon: Icon.BulletPoints,
    system: SUMMARIZE_SYSTEM_PROMPT,
    preview: true,
  },
];

function ResultView({ title, markdown }: { title: string; markdown: string }) {
  return (
    <Detail
      navigationTitle={title}
      markdown={markdown}
      actions={
        <ActionPanel>
          <Action.CopyToClipboard title="Copy Summary" content={markdown} />
          <Action.Paste
            title="Paste Summary"
            content={markdown}
            shortcut={{ modifiers: ["cmd"], key: "return" }}
          />
        </ActionPanel>
      }
    />
  );
}

export default function Command() {
  const prefs = getPreferenceValues<Preferences>();
  const { push } = useNavigation();
  const [searchText, setSearchText] = useState("");
  const [sourceText, setSourceText] = useState<string | null>(null);
  const [sourceKind, setSourceKind] = useState<"selection" | "clipboard" | "empty">("empty");
  const [isLoadingInput, setIsLoadingInput] = useState(true);
  const [isRunning, setIsRunning] = useState(false);

  useEffect(() => {
    let cancelled = false;
    readInputText().then(({ text, kind }) => {
      if (cancelled) return;
      setSourceText(text);
      setSourceKind(kind);
      setIsLoadingInput(false);
    });
    return () => {
      cancelled = true;
    };
  }, []);

  const items = useMemo(() => {
    const q = searchText.trim();
    const ql = q.toLowerCase();
    const matched = PRESETS.filter(
      (p) => !ql || p.title.toLowerCase().includes(ql) || p.subtitle.toLowerCase().includes(ql),
    );
    if (q) {
      matched.push({
        id: "custom",
        title: `Custom: ${q}`,
        subtitle: "Run this instruction on the text",
        icon: Icon.Message,
        system: `${q}. Unless instructed otherwise, respond in the same language as the input text. Return ONLY the resulting text with no commentary.`,
      });
    }
    return matched;
  }, [searchText]);

  async function execute(item: PresetAction, mode: "paste" | "copy" | "preview") {
    if (!sourceText?.trim()) {
      await showToast({ style: Toast.Style.Failure, title: "No text selected or in clipboard" });
      return;
    }
    if (isRunning) return;

    setIsRunning(true);
    const toast = await showToast({
      style: Toast.Style.Animated,
      title: `${item.title}…`,
      message: prefs.model?.trim() || "default model",
    });

    try {
      const result = await runLlm(sourceText, item.system, prefs);
      await toast.hide();
      if (mode === "preview") {
        push(<ResultView title={item.title} markdown={result} />);
      } else if (mode === "paste") {
        await closeMainWindow();
        await Clipboard.paste(result);
      } else {
        await Clipboard.copy(result);
        await showHUD("Copied result");
      }
    } catch (err) {
      toast.style = Toast.Style.Failure;
      toast.title = "LLM failed";
      toast.message = err instanceof Error ? err.message : String(err);
    } finally {
      setIsRunning(false);
    }
  }

  const sectionSubtitle =
    sourceKind === "selection"
      ? `Selection (${sourceText?.length ?? 0} chars)`
      : sourceKind === "clipboard"
        ? `Clipboard (${sourceText?.length ?? 0} chars)`
        : isLoadingInput
          ? "Reading text…"
          : "No text found";

  return (
    <List
      isLoading={isLoadingInput || isRunning}
      filtering={false}
      searchText={searchText}
      onSearchTextChange={setSearchText}
      searchBarPlaceholder="Pick an action or type a custom instruction…"
    >
      <List.Section title="LLM Tidy" subtitle={sectionSubtitle}>
        {items.map((item) => (
          <List.Item
            key={item.id}
            icon={item.icon}
            title={item.title}
            subtitle={item.subtitle}
            actions={
              <ActionPanel>
                {item.preview ? (
                  <>
                    <Action title="View Summary" icon={Icon.Eye} onAction={() => execute(item, "preview")} />
                    <Action
                      title="Copy Summary"
                      icon={Icon.CopyClipboard}
                      shortcut={{ modifiers: ["cmd"], key: "return" }}
                      onAction={() => execute(item, "copy")}
                    />
                    <Action
                      title="Paste Summary"
                      icon={Icon.Clipboard}
                      shortcut={{ modifiers: ["cmd", "shift"], key: "return" }}
                      onAction={() => execute(item, "paste")}
                    />
                  </>
                ) : (
                  <>
                    <Action title="Paste Result" icon={Icon.Clipboard} onAction={() => execute(item, "paste")} />
                    <Action
                      title="Copy Result"
                      icon={Icon.CopyClipboard}
                      shortcut={{ modifiers: ["cmd"], key: "return" }}
                      onAction={() => execute(item, "copy")}
                    />
                  </>
                )}
              </ActionPanel>
            }
          />
        ))}
      </List.Section>
    </List>
  );
}
