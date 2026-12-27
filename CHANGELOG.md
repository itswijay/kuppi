# Changelog

What changed and why, newest first.

## 1.1.1 (2026-12-27)

- Allow `<sup>` and `<sub>` so maths and science pages can write powers and indexes
  properly (2<sup>5</sup>, H<sub>2</sub>O). Found on a prime number page.
- Full-page phone shots now cover long pages: Chrome stopped at 16000 px, so a long quiz
  page lost its last questions. The page is now shot in slices and joined.
- Turn off font ligatures in code, so `<=` and `==` show as typed, not as joined symbols.

## 1.1.0 (2026-12-27)

- Settings file: `~/.config/kuppi/config` holds each user's settings (`writer`,
  `agy_model`, `output_dir`, `share_access`, `private_terms`, `style_notes`), outside the
  skill so updates never overwrite them. `kuppi-page.sh init` creates it, `kuppi-page.sh
  config` shows what is in use, and `KUPPI_<KEY>` overrides a setting for one run. This
  replaces the `KUPPI_AGY_MODEL` and `KUPPI_PRIVATE_TERMS` variables (still honoured).
- Share option: `/kuppi share <topic>` (or "share it" after a page) publishes the page to a
  link, using a publishing skill such as here-now when one is available. Never automatic.
- New `kuppi-page.sh scan`: a privacy check that runs before every publish, because pages
  can mention the user's own setup. It checks home paths, username, computer name,
  emails, private IPs and key-like strings, plus the `private_terms` setting and the
  personal details the agent noted in `personal.txt` while writing.

## 1.0.1 (2026-12-27)

- agy is now clearly the recommended writer, in the README and the skill: Gemini writes
  more natural, warm and relatable Sinhala than most agents. Without agy, the reply
  suggests installing it.

## 1.0.0 (2026-12-27)

First public release.

- Explanation pages in casual spoken Sinhala: dark theme, Noto Sans Sinhala, sources footer.
- Facts gathered in English first; the Sinhala is written by agy (Gemini) when installed,
  otherwise by the agent itself.
- Every page ends with a Summary box.
- Quiz mode (`/kuppi quiz`): questions covering every section, answers hidden in
  click-to-open boxes.
- Drawn diagrams (`layout` and `flow` blocks) instead of text-character drawings, which
  break apart in browsers that pick a different font and cannot hold Sinhala.
- Numbers, names and titles stay plain text; code boxes are only for commands, code and
  paths, in a fixed-width font.
- `kuppi-page.sh`: `check` (tags, dashes, must-haves, summary, quiz, diagrams), `build`,
  and `shot` (Chrome at desktop and phone width, whole page with quiz answers open, plus
  Firefox or Zen when installed).
