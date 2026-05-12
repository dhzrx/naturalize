# Naturalize

Strip AI-isms from any text and make it sound like a real person wrote it. A portable editor prompt that runs on Claude, ChatGPT, Hermes, and any OpenAI-compatible model — plus IDE rules for Cursor, Windsurf, and OpenCode.

29 detection patterns. A second-pass "obviously AI generated" audit. Optional voice calibration from a sample of your own writing.

## What it does

Given AI-generated or AI-edited text, Naturalize:

1. Identifies signs of AI writing — significance inflation, em dash overuse, rule-of-three lists, copula avoidance ("serves as" instead of "is"), sycophantic openers, knowledge-cutoff hedging, and 23 more.
2. Rewrites the text in plain, varied prose.
3. Runs a second pass: "What still makes this sound like AI?" and revises.
4. Optionally matches a sample of your own writing so the output sounds like you, not like a clean-but-generic style guide.

## Install per platform

| Platform | Format | One-time setup |
|---|---|---|
| Claude Code | Skill (`SKILL.md`) | Clone into `~/.claude/skills/naturalize/` |
| OpenCode | Skill (`SKILL.md`) | Clone into `~/.config/opencode/skills/naturalize/` (or reuse the Claude Code location) |
| ChatGPT | Custom GPT or system prompt | Paste `system-prompt.md` into a Custom GPT or your system message |
| Hermes / OpenAI-compatible API | System prompt | Send `system-prompt.md` as the `system` message — see `examples/` |
| Cursor | `.cursorrules` | Place `.cursorrules` at the root of any repo |
| Windsurf | `.windsurfrules` | Place `.windsurfrules` at the root of any repo |

### Claude Code

```bash
mkdir -p ~/.claude/skills
git clone https://github.com/dhzrx/naturalize.git ~/.claude/skills/naturalize
```

Then in Claude Code:

```
/naturalize

[paste your text]
```

### OpenCode

```bash
mkdir -p ~/.config/opencode/skills
git clone https://github.com/dhzrx/naturalize.git ~/.config/opencode/skills/naturalize
```

OpenCode also scans `~/.claude/skills/`, so a single clone there works for both.

### ChatGPT (Custom GPT)

1. Go to ChatGPT → **Explore GPTs** → **Create**.
2. In the **Instructions** field, paste the full contents of [`system-prompt.md`](system-prompt.md).
3. Name it "Naturalize". Save.
4. Use it like: `Naturalize this: [paste text]`.

For a quick one-off without making a Custom GPT, paste `system-prompt.md` as your first message and ask ChatGPT to act on it for the rest of the conversation.

### Hermes / OpenAI-compatible API

Works against any OpenAI-compatible endpoint: OpenRouter, Together AI, vLLM, LiteLLM, Anyscale, Fireworks, your own deployment, etc. Hermes models (NousResearch) work well as targets — they're trained for instruction-following and don't aggressively override the system prompt.

See [`examples/python-openai.py`](examples/python-openai.py) for a working script. Also `examples/curl.sh`.

```python
from openai import OpenAI
client = OpenAI(base_url="https://openrouter.ai/api/v1", api_key="...")
system_prompt = open("system-prompt.md").read()

response = client.chat.completions.create(
    model="nousresearch/hermes-3-llama-3.1-405b",  # or any model
    messages=[
        {"role": "system", "content": system_prompt},
        {"role": "user", "content": "Naturalize this: <your text>"},
    ],
)
print(response.choices[0].message.content)
```

### Cursor / Windsurf

```bash
git clone https://github.com/dhzrx/naturalize.git
cp naturalize/.cursorrules /path/to/your/repo/.cursorrules
# or for Windsurf:
cp naturalize/.windsurfrules /path/to/your/repo/.windsurfrules
```

Or just download `.cursorrules` / `.windsurfrules` directly into any repo. Cursor and Windsurf will pick it up automatically and apply the rules to anything the agent writes in that workspace.

## Voice calibration

By default Naturalize produces clean, varied prose with a default "has a pulse" voice. To make the output sound like *you* instead, give it a sample of your own writing first:

```
Naturalize this. Here's 2-3 paragraphs of my writing for voice matching:

[paste your own writing]

Now naturalize this:

[paste the AI text]
```

It will read the sample, note your sentence rhythm and word choices, and rewrite to match — instead of producing generic "clean" output.

## The 29 patterns (summary)

### Content
| # | Pattern | Quick example fix |
|---|---|---|
| 1 | Significance inflation | "pivotal moment in the evolution of..." → state the actual fact |
| 2 | Notability name-dropping | "cited in NYT, BBC, FT..." → cite the specific argument |
| 3 | Superficial `-ing` analyses | "symbolizing, reflecting, showcasing..." → cut or replace with sources |
| 4 | Promotional language | "nestled within the breathtaking region" → "is a town in the region" |
| 5 | Vague attributions | "experts believe" → specific source |
| 6 | Formulaic "challenges" sections | "Despite challenges... continues to thrive" → specific facts |

### Language
| # | Pattern | Quick example fix |
|---|---|---|
| 7 | AI vocabulary | "testament, landscape, showcasing" → plain alternatives |
| 8 | Copula avoidance | "serves as / features / boasts" → "is / has" |
| 9 | Negative parallelisms / tailing negations | "It's not just X, it's Y" → state Y directly |
| 10 | Rule of three | "innovation, inspiration, and insights" → natural item count |
| 11 | Synonym cycling | "protagonist / hero / central figure" → pick one |
| 12 | False ranges | "from Big Bang to dark matter" → list directly |
| 13 | Passive voice / subjectless fragments | "No config needed" → "You don't need a config" |

### Style
| # | Pattern | Quick example fix |
|---|---|---|
| 14 | Em dash overuse | `—` → commas or periods |
| 15 | Boldface overuse | `**KPIs**` → `KPIs` |
| 16 | Inline-header lists | `**Speed:** ...` → prose |
| 17 | Title Case headings | "Strategic Negotiations" → "Strategic negotiations" |
| 18 | Emojis | Remove |
| 19 | Curly quotes | `"..."` → `"..."` |
| 26 | Hyphenated word pairs | "cross-functional, data-driven" → unhyphenate common pairs |
| 27 | Persuasive authority tropes | "at its core, what matters is..." → state the point |
| 28 | Signposting | "Let's dive in" → start with content |
| 29 | Fragmented headers | Heading + restatement → drop the restatement |

### Communication
| # | Pattern | Quick example fix |
|---|---|---|
| 20 | Chatbot artifacts | "I hope this helps!" → cut |
| 21 | Cutoff disclaimers | "While details are limited..." → find sources or cut |
| 22 | Sycophantic tone | "Great question!" → answer directly |

### Filler & hedging
| # | Pattern | Quick example fix |
|---|---|---|
| 23 | Filler phrases | "In order to" → "To" |
| 24 | Excessive hedging | "could potentially possibly" → "may" |
| 25 | Generic conclusions | "The future looks bright" → specific plans |

Full pattern definitions with before/after examples live in [`SKILL.md`](SKILL.md).

## Files in this repo

```
naturalize/
├── README.md              ← you are here
├── SKILL.md               ← Claude Code / OpenCode skill (YAML frontmatter + body)
├── system-prompt.md       ← Plain system prompt (ChatGPT, Hermes, any API)
├── .cursorrules           ← Cursor IDE rules
├── .windsurfrules         ← Windsurf IDE rules
├── examples/
│   ├── python-openai.py   ← Python script using OpenAI SDK against any OAI-compatible endpoint
│   └── curl.sh            ← curl one-liner against any OAI-compatible endpoint
└── LICENSE                ← MIT (with original-author attribution preserved)
```

## Inspired by

This is a rebrand and multi-platform repackaging of [@blader's `humanizer`](https://github.com/blader/humanizer) — the original Claude Code skill that this work builds on. The pattern catalog itself comes from [Wikipedia's "Signs of AI writing"](https://en.wikipedia.org/wiki/Wikipedia:Signs_of_AI_writing) guide, maintained by WikiProject AI Cleanup. If you find this useful, the upstream is worth a star.

Naturalize's contribution on top of the original:

- Rebranded for shared team use across organizations.
- Added standalone system-prompt format for ChatGPT, Hermes, and any OpenAI-compatible runtime.
- Added Cursor and Windsurf IDE rule files.
- Added working API examples (Python + curl).
- Tightened framing for non-Claude runtimes.

## License

MIT. Original copyright © 2025 Siqi Chen (`blader`) is preserved in [LICENSE](LICENSE). Fork copyright © 2026 dhzrx.

## Version

**1.0.0** — Initial Naturalize release. Forked from humanizer 2.5.1.
