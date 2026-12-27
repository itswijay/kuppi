# kuppi

An agent skill that explains anything in **casual, spoken Sinhala**, as a clean dark
web page with drawn diagrams, a summary and an optional quiz.

Named after a *kuppi*: the session where a friend explains a subject the night before
the exam, in everyday Sinhala, with technical words left in English the way we actually
talk, and a few quick questions at the end.

![The top of a kuppi page about Docker](docs/kuppi-page-top.png)

## What you get

- **A real explanation, not a word-for-word translation.** Facts are gathered in English
  first, then written in natural Sinhala. Terms like *server*, *deploy* or *container*
  stay in English.
- **Drawn diagrams.** Layout boxes and numbered step flows, drawn with HTML and CSS, so
  Sinhala text fits and they work on a phone.
- **A summary** at the end of every page.
- **Quiz mode.** Questions that cover every section, with each answer hidden until you
  tap it.
- **Checked before you see it.** A script checks that commands, numbers and names
  survived, and the page is screenshotted in Chrome (and Firefox or Zen if present).

| Diagrams | Summary and quiz |
| --- | --- |
| ![Layout and flow diagrams](docs/kuppi-diagrams.png) | ![Summary box and quiz with one answer open](docs/kuppi-summary-quiz.png) |

See a full example: [examples/docker.html](examples/docker.html) (download it and open
it in your browser).

## The study method behind it

Every kuppi page is built on the **Cornell note-taking method**, created by Walter Pauk at
Cornell University in the 1950s and described in his book *How to Study in College*. A
Cornell page has three parts, and a kuppi page follows the same shape:

| Cornell page | kuppi page |
| --- | --- |
| **Notes**: the main content | The explanation, with diagrams |
| **Cues**: questions to test yourself with | Quiz mode: questions that cover every section, answers hidden |
| **Summary**: the whole page in a few sentences | The Summary box at the end |

Why this helps you actually remember, not just read:

- **Active recall.** Trying to answer from memory before you look is one of the most
  reliable ways to make something stick, much better than reading it again (the
  "testing effect", Roediger and Karpicke, 2006). That is why every answer starts hidden.
- **Summarising.** A short summary ties the ideas together, so you keep the big picture,
  not only loose facts.
- **Words and pictures together.** A diagram next to the text gives you a second way to
  recall the same idea.
- **Your own language.** Reading a hard topic in the Sinhala you think and speak in, with
  the technical words still in English, takes away one layer of difficulty, so your
  effort goes into the idea itself.

Tip: open the page again a few days later and do only the quiz. Coming back after a gap
(spaced repetition) is what turns "I read it" into "I know it".

## Install

With the [skills](https://github.com/vercel-labs/skills) CLI (works with Claude Code,
OpenCode, Codex and other agents):

```sh
npx skills add itswijay/kuppi
```

Or copy `skills/kuppi` into your agent's skills folder, for example
`~/.claude/skills/kuppi` for Claude Code.

## Use

```
/kuppi What is Kubernetes
/kuppi quiz How Git branching works
/kuppi share What is an API
/kuppi https://some-article-or-docs-page
/kuppi ./notes/lecture-3.md
```

Plain requests work too: *"explain OAuth in casual Sinhala"*, *"translate this to
Sinhala"*, *"make Sinhala revision questions for this"*.

The page is saved in `~/sinhala/` (or your current project) and opened in your browser.
With `share`, it is also published to a link you can send to friends (see below).
Your agent replies in English, because most terminals cannot show Sinhala properly.

## Requirements

- An agent that supports skills (Claude Code, OpenCode, Codex, ...).
- `bash` and `python3`.
- A Sinhala font: [Noto Sans Sinhala](https://fonts.google.com/noto/specimen/Noto+Sans+Sinhala)
  is best (`sudo dnf install google-noto-sans-sinhala-vf-fonts` on Fedora,
  `sudo apt install fonts-noto-core` on Debian/Ubuntu). The built-in Sinhala fonts on
  Windows and macOS also work.
- Recommended: agy (the Antigravity CLI), for the most natural Sinhala (see below).
- Optional: Chrome or Chromium for the screenshot check, `uv` for full-page shots,
  Firefox or Zen for a second engine, the here-now skill for sharing.

### Who writes the Sinhala?

**Recommended: install agy (the Antigravity CLI).** When agy is installed, Gemini writes
the Sinhala, and it gives the most natural, warm and relatable Sinhala: it reads like a
friend talking, not like a translation. It also saves your main agent's tokens. The
`agy_model` setting chooses the model.

Without agy, your own agent writes the Sinhala. That works, but it usually sounds a bit
more formal and less natural.

Either way, the facts and checks come from your agent, and the Sinhala goes straight into
the page file, never into the chat.

### Sharing a page

`/kuppi share <topic>` (or "share it" after any page) publishes the page so your study
group can open it on their phones. It needs a publishing skill; the recommended one is
[here-now](https://github.com/heredotnow/skill):

```sh
npx skills add heredotnow/skill
```

Pages are never published unless you ask. Before publishing, `kuppi-page.sh scan` checks
the page for personal details: home folder paths, your username, emails and keys, any
personal details the agent used while writing, and the words in your `private_terms`
setting. Links follow your `share_access` setting (public by default); you can also ask
for a password or invite-only access for one page. Without a here.now account a link lasts 24 hours.

No publishing skill? The HTML file works on its own, so you can just send the file.

## How it works

1. Gather the facts in English (read the URL or file, look up anything that changes).
2. Build a prompt from the fixed writing rules (`prompt-header.md`), the diagram blocks
   (`prompt-diagrams.md`) and, in quiz mode, the quiz rules (`prompt-quiz.md`).
3. The writer produces an HTML fragment.
4. `kuppi-page.sh check` makes sure it is valid and nothing important was lost.
5. `kuppi-page.sh build` puts it in `template.html`.
6. `kuppi-page.sh shot` screenshots it at desktop and phone width for a last look.
7. Only with `share`: `kuppi-page.sh scan` checks for personal details, then the page is
   published.

## Settings

Your personal settings live in one file, `~/.config/kuppi/config`, outside the skill, so
updating kuppi never overwrites them. You do not need it: everything has a default.

```sh
~/.agents/skills/kuppi/kuppi-page.sh init     # create the file, with comments
~/.agents/skills/kuppi/kuppi-page.sh config   # show the settings in use
```

(The path depends on where your agent keeps skills.)

```ini
writer        = auto        # auto (agy when installed), agy, or agent
agy_model     = gemini-4-hydrogen-high
output_dir    = ~/sinhala
share_access  = public      # public or password
private_terms = My Company, secret-project
style_notes   = Keep pages short. Use cricket examples where they fit.
```

Or just tell your agent: "always share with a password", "save pages in
~/Documents/kuppi", "never mention my company". It updates the file for you. Any setting
can also be set for one run with `KUPPI_<KEY>`, for example `KUPPI_WRITER=agent`.

## Make it yours

Settings cover personal wishes. To change kuppi itself, everything is plain text: the
tone in `prompt-header.md`, the colours and layout in `template.html`, the quiz style in
`prompt-quiz.md`.

## License

[MIT](LICENSE)
