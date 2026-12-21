// check:design-tokens: colours and control heights come from .claude/design/DESIGN.md tokens only
// (.claude/rules/stack/components.md). shadcn primitives and the stylesheet that defines the tokens are skipped.
import { SRC, TEST_FILE, lineAt, loadConfig, read, report, walk } from "./lib.mjs";

const config = await loadConfig();
const skip = (f) => TEST_FILE.test(f) || config.designTokens.skip.some((p) => f.startsWith(p));
const COLOUR = [
  /#[0-9a-fA-F]{3,8}\b(?![-\w])/g,
  /\b(?:bg|text|border|ring|fill|stroke|from|to|via|outline|divide|shadow|decoration|accent|caret)-(?:slate|gray|zinc|neutral|stone|red|orange|amber|yellow|lime|green|emerald|teal|cyan|sky|blue|indigo|violet|purple|fuchsia|pink|rose)-\d{2,3}\b/g,
  /\b(?:bg|text|border|ring|fill|stroke)-(?:white|black)\b/g,
  /\[(?:#|rgba?\(|hsla?\(|oklch\()[^\]]*\]/g,
  /\b(?:rgba?|hsla?|oklch)\(\s*\d/g,
];
// Shortcut: a control is a JSX tag of this list with h-N in the same tag; a height set through a variable slips by
const CONTROL_HEIGHT = /<(?:Button|Input|SelectTrigger|button|input|select)\b(?:=>|[^>])*?\bh-(?:\d+(?:\.\d+)?|\[[^\]]+\])(?=[\s"'`}])/g;

const violations = [];
for (const file of walk(SRC).filter((f) => /\.(tsx?|css)$/.test(f) && !skip(f))) {
  const text = read(file);
  for (const re of COLOUR) for (const m of text.matchAll(re)) violations.push(`${file}:${lineAt(text, m.index)} colour "${m[0]}"; use a DESIGN.md token`);
  for (const m of text.matchAll(CONTROL_HEIGHT)) violations.push(`${file}:${lineAt(text, m.index)} control height in a class; use the DESIGN.md control height token`);
}

report("check:design-tokens", violations, config);
