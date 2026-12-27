---
name: kuppi
description: >
  Explain a concept, technology, tool or web page in casual spoken Sinhala, as a
  dark-theme HTML page with drawn diagrams, a summary and an optional quiz with hidden
  answers. Facts are gathered in English first; the Sinhala is written by agy (Gemini)
  when it is installed, otherwise by the agent itself; scripts check and build the page.
  Use when the user says /kuppi, or asks to "explain in Sinhala", "explain me in casual
  sinhala", for Sinhala revision questions, to translate English to Sinhala, or to share
  a kuppi page online.
argument-hint: "[quiz] [share] <topic, URL or file>"
---

# Kuppi: Sinhala explainer

Named after a *kuppi*, the casual session where a friend explains a subject before the
exam in everyday Sinhala, often with a few quick questions at the end.

The result is always a page opened in the browser, not Sinhala in the chat: many
terminals cannot shape Sinhala script, so it shows up broken there. The page needs a
Sinhala font on the computer (Noto Sans Sinhala is best; the system Sinhala fonts on
Windows and macOS also work).

Files next to this SKILL.md:

- `template.html`: the page shell (dark theme, Noto Sans Sinhala, diagrams, quiz, sources).
- `prompt-header.md`: fixed writing rules, always first in the prompt (includes the summary).
- `prompt-diagrams.md`: the diagram blocks the writer may use (always added).
- `prompt-quiz.md`: extra rules added only in quiz mode.
- `kuppi-page.sh`: `check`, `build`, `shot`, `scan` helpers. Run it by its full path.

`$SKILL` below means this skill's folder (the folder this file is in).

## Settings

Each user's settings live in one plain-text file outside the skill, so updates never
overwrite them. Read them at the start of every run:

```sh
$SKILL/kuppi-page.sh config
```

| Setting | Default | What it does |
| --- | --- | --- |
| `writer` | `auto` | Who writes the Sinhala: `auto` (agy when installed, otherwise you), `agy`, or `agent` |
| `agy_model` | `gemini-4-hydrogen-high` | The agy model |
| `output_dir` | `~/sinhala` | Where pages go when they do not belong to the current project |
| `share_access` | `public` | How shared pages are published: `public` or `password` |
| `private_terms` | (empty) | Words that must never appear in a shared page, comma separated |
| `style_notes` | (empty) | Extra writing wishes added to every page, in plain English |

The file is `~/.config/kuppi/config` (`kuppi-page.sh init` creates it with comments). Any
setting can be overridden for one run with `KUPPI_<KEY>`, for example `KUPPI_WRITER=agent`.

When the user asks for a lasting personal change ("always share with a password", "save
pages in ~/Documents/kuppi", "keep pages short", "never mention my company"), run `init`
if the file does not exist, then edit that setting in the file. Do not edit the skill for
personal preferences.

## Options

- `/kuppi <topic>`: the explanation, ending with a **Summary** box (always included).
- `/kuppi quiz <topic>`: the same, plus a **Test yourself** section after the summary:
  numbered questions that cover every section, each answer hidden in a `<details>` box
  the user clicks to open, one at a time. Also use quiz mode when the user asks for
  questions, a quiz, self-test or revision questions in their own words.

- `/kuppi share <topic>`: make the page, then publish it to a link others can open (step
  8). `quiz` and `share` can be combined: `/kuppi quiz share <topic>`. Also share when the
  user asks to share, publish or send a link to a page you made.

The topic can be plain words, a URL or a file path.

## Hard rules

- **No Sinhala in the chat.** Not in replies, not in quoted output. Check the page with
  the scripts and screenshots, not by printing it. Reply in the language the user writes
  in (usually English).
- **Facts first, in English.** The writer only explains the facts you give it. Wrong
  facts come from you, so check anything that changes over time.
- **Never send an outside tool** (agy or any other) secrets, `.env` files, credentials,
  or private notes. Explaining public topics is fine. Follow any stricter rules in the
  user's own instructions.
- Never give agy flags that skip its permission checks (`--dangerously-skip-permissions`,
  `--mode auto`).
- No em or en dashes anywhere (the check script fails on them).
- Do not publish the page anywhere unless the user asks (`share`, or in their own
  words), and never before the privacy scan in step 8 passes.

## Steps

### 1. Gather the facts (English)

- A URL: read it. For GitHub files, `gh api repos/<owner>/<repo>/contents/<path> -H
  "Accept: application/vnd.github.raw"` is fast and exact. For agent skills, read the
  real `SKILL.md` and its bundled files, not just the marketing page.
- A topic: use what you know, plus documentation or a search for anything that changes
  over time (versions, prices, commands).
- A file: read it.
- Make it personal when it fits: if you know the user's setup or project (from their
  instructions or the current folder), connect to it with one concrete example. A quick
  local check that proves the example beats a guess. Never put private details in.
  Write every personal detail you do use (a folder, project or tool name from the user's
  own setup) as one line in `$D/personal.txt`; the privacy scan in step 8 uses it.
- Note the commands the user would actually run, adjusted to their setup.
- Keep the source URLs for the footer.

Work in a scratch folder: `D=<scratch dir>/kuppi-<slug>`; `mkdir -p "$D"`.

### 2. Write the prompt

Write `$D/prompt.txt`: the contents of `$SKILL/prompt-header.md`, then
`$SKILL/prompt-diagrams.md`, then (quiz mode only) `$SKILL/prompt-quiz.md`, then the
topic part:

```
Topic: <one line>

Use these facts only, do not invent anything:
1. ...
2. ...

Show these exactly, inside <pre> (commands, code, sample output):
...

Sections (h2 each): <list>. Start with an h1 title. Then the summary section (and the
quiz in quiz mode) as the rules above say.
```

If the `style_notes` setting is not empty, add it right after the header part as
`Extra wishes from the reader: <style_notes>`.

**Diagrams.** Never ask for a text-character drawing in `<pre>`: browsers that pick a
different font break the lines apart, and it cannot hold Sinhala. Where a picture helps,
write the diagram yourself in the topic part as the exact HTML skeleton from
`prompt-diagrams.md`, with English text, and say which section it goes in and that the
text inside should be translated:

- **layout** (`<div class="layout cols-...">` with `area` boxes): page or screen layouts,
  parts of a system, side-by-side comparisons. `wide` spans the full width; `c1`-`c4`
  colour the boxes.
- **flow** (`<div class="flow">` with `step` boxes): any process or ordered steps.
  Numbers and arrows are added by the page.

For anything these cannot show (a real chart, a network with many links), leave it out
and say so in the reply, rather than faking it with characters.

Good default sections: what it is, why it matters, how it works, an example, how it
connects to the user's setup, good and bad sides, how to install or start. Drop the ones
that do not fit. Ask for a small table where a comparison helps.

### 3. Write the Sinhala

Pick the writer from the `writer` setting: `agy` or `agent` mean exactly that; `auto`
means agy when it is installed (`command -v agy`), otherwise you. If the setting says
`agy` but agy is missing or fails twice, write it yourself and say so in the reply.

**agy, when it is installed** (`command -v agy`): the recommended writer. Gemini writes
the most natural, friendly Sinhala, and it saves your own tokens:

```sh
agy -p "Do not use any tools, do not run commands and do not create files. Reply directly with the answer text only.

$(cat "$D/prompt.txt")" --model "$($SKILL/kuppi-page.sh config --get agy_model)" --mode plan > "$D/body.raw"
```

It takes 1-3 minutes, so tell the user it is running. Empty output with exit 0 means a
tool was blocked: check the command still starts with the "Do not use any tools" line,
then retry once.

**Yourself, when agy is not installed.** Treat `$D/prompt.txt` as your own instructions
and write the HTML fragment straight into `$D/body.raw` with your file-writing tool, never
into the chat. Write the diagrams directly in Sinhala there (the English skeleton in the
prompt is only the shape to follow).
Write natural, spoken Sinhala, the way a Sri Lankan friend would talk, not a word-for-word
translation of English. In the reply, add one line recommending agy: with agy installed,
Gemini writes noticeably more natural, friendly Sinhala.

### 4. Check it

```sh
$SKILL/kuppi-page.sh check [--quiz] "$D/body.raw" "<must-have 1>" "<must-have 2>" ...
```

Must-haves are the exact commands, numbers, code and names that have to survive. It
checks: not empty, Sinhala present, no long dashes, only allowed tags, no markdown
fences, no script or style, the summary box is there, diagram blocks use known classes,
no `<pre>` holds a text-character diagram, and each must-have string is present. With
`--quiz` it also checks there is at least one question per section, every question has
an answer, and no answer starts open.

On failure, fix small things with `sed` (for example a stray fence), or write again with
a sharper prompt. When agy wrote it, do not rewrite its Sinhala by hand; ask agy again.

### 5. Build the page

Write `$D/sources.txt`, one source per line as `Label|URL`. Then:

```sh
$SKILL/kuppi-page.sh build "$D/body.raw" "<out.html>" "<page title in English>" "$D/sources.txt"
```

Output path: the current project folder if the explanation belongs to that project;
otherwise `<output_dir>/<slug>.html` (`kuppi-page.sh config --get output_dir`; slug in
lowercase with hyphens). Do not overwrite an existing file without asking; add `-2` instead.

### 6. Look at it

```sh
$SKILL/kuppi-page.sh shot "<out.html>" "$D"
```

It finds a Chrome or Chromium and makes `$D/shot-1366.png` and `$D/shot-390.png` (top of
the page), plus `$D/full-390-part1.png`, `-part2.png`, ... (the whole page at phone
width, in parts, with every quiz answer opened; needs `uv`). If Zen or Firefox is
installed it also makes `$D/ff-1366.png` and `$D/ff-390.png`, because the Firefox engine
can pick different fonts.

Read the shots: the text is Sinhala (the font renders), numbers and names are plain text
(not code boxes), headings, boxes, tables and diagrams look right, the summary box and
quiz look right, nothing overflows sideways. If no browser is found, or you cannot view
images, say so in the reply and ask the user to look the page over.

Then open the page: `xdg-open "<out.html>"` on Linux, `open "<out.html>"` on macOS.

### 7. Reply

- The full path to the page, and that it is open.
- A short summary of what the page explains (a few bullets, same facts, no Sinhala).
- One line on how it was checked: who wrote the Sinhala, that scripts checked the
  must-haves and dashes, and that screenshots looked right, so the user should skim the
  wording.
- Sources as links.
- If the topic is something to install or try, end by asking whether to do it. Do not do
  it before the user says yes.

### 8. Share (only when asked)

A shared page is public to anyone who gets the link, so check it first:

```sh
$SKILL/kuppi-page.sh scan "<out.html>" --terms-file "$D/personal.txt"
```

It flags home folder paths, the username, the computer's name, email addresses, private
IP addresses and things that look like keys, plus the user's `private_terms` setting and
every line in `$D/personal.txt` (the personal details you noted in step 1). Also add as
extra arguments any private topics the user's own instructions mention. Remove what does
not belong (rebuild the page with a corrected prompt), or ask the user if it is unclear.

Then publish:

- If a publishing skill is available (for example **here-now**), load it and follow its
  instructions to publish the page as a single-file site. Use the `share_access` setting
  (`public` or `password`) unless the user asks for something else this time, such as
  invite-only access. Without a here.now account the
  link expires after 24 hours; say so, and mention that signing in makes it permanent.
- If no publishing tool is available, say so and tell the user the HTML file works on its
  own: they can send the file itself, and it opens on any phone or computer with a Sinhala
  font (phones have one built in).

In the reply, give the link first, then the local path.

## Translating instead of explaining

Same steps, but the facts are the English text itself. Ask for natural everyday Sinhala
that keeps the meaning and structure, with technical terms in English where Sri Lankans
normally would. Must-haves: every number, name and command in the source.

## Obsidian notes

When the Sinhala goes into an Obsidian note instead of a page, ask for Markdown (not
HTML) and write it straight into the vault (Obsidian renders Sinhala). Skip `build` and
`shot`; still run `check --md`.

## Improving this skill

When the user wants these pages different (tone, length, layout, colours, sections),
change the right file, not just the one page:

- Tone and writing rules: `prompt-header.md`.
- Diagrams: `prompt-diagrams.md` and the diagram part of `template.html`.
- Quiz: `prompt-quiz.md`.
- Look and layout: `template.html` (test 1366 and 390 wide, and 12px and 20px root font).
- Steps and checks: this file or `kuppi-page.sh`.

Changes that only suit one person (their folders, their writer, their style) belong in
their settings file (see "Settings"), not here. If this skill is a git clone the user
owns, add a line to its `CHANGELOG.md` saying what changed and why, and offer to commit.
