# Changelog

What changed and why, newest first.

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
