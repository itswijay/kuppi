#!/usr/bin/env bash
# Helpers for the kuppi skill: check the Sinhala fragment, build the dark page, screenshot it.
#
#   kuppi-page.sh check [--md] [--quiz] <body.raw> [must-have ...]
#   kuppi-page.sh build <body.raw> <out.html> <title> [sources.txt]
#   kuppi-page.sh shot  <page.html> <out-dir>
#   kuppi-page.sh scan  <page.html> [--terms-file f] [term ...]   (privacy check before sharing)
#
# sources.txt: one "Label|URL" per line. Needs bash and python3; `shot` also needs a
# Chrome or Chromium (Zen/Firefox and uv are optional extras).
set -euo pipefail

HERE="$(cd "$(dirname "$(readlink -f "${BASH_SOURCE[0]}")")" && pwd)"

die() { echo "error: $*" >&2; exit 1; }

CONFIG_FILE="${KUPPI_CONFIG:-${XDG_CONFIG_HOME:-$HOME/.config}/kuppi/config}"

# Prints the settings in use as key<TAB>value<TAB>source, or one value with --get.
read_config() {
    python3 -I - "$CONFIG_FILE" "$@" <<'PY'
import os, sys
path, args = sys.argv[1], sys.argv[2:]
defaults = {
    "writer": "auto",
    "agy_model": "gemini-4-hydrogen-high",
    "output_dir": "~/sinhala",
    "share_access": "public",
    "private_terms": "",
    "style_notes": "",
}
values = {k: (v, "default") for k, v in defaults.items()}
unknown = []
if os.path.isfile(path):
    for n, line in enumerate(open(path, encoding="utf-8"), 1):
        line = line.split(" #", 1)[0].strip()
        if not line or line.startswith("#"):
            continue
        if "=" not in line:
            unknown.append(f"line {n}: no '='")
            continue
        k, v = (x.strip() for x in line.split("=", 1))
        if k in defaults:
            values[k] = (v, "file")
        else:
            unknown.append(f"line {n}: unknown setting '{k}'")
for k in defaults:
    env = os.environ.get("KUPPI_" + k.upper())
    if env is not None:
        values[k] = (env, "env KUPPI_" + k.upper())
if args[:1] == ["--get"]:
    k = args[1] if len(args) > 1 else ""
    if k not in defaults:
        sys.exit(f"unknown setting: {k}")
    print(os.path.expanduser(values[k][0]) if k == "output_dir" else values[k][0])
    sys.exit(0)
print(f"settings file: {path}" + ("" if os.path.isfile(path) else " (not created; all defaults)"))
for k, (v, src) in values.items():
    print(f"{k}\t{v or '(empty)'}\t{src}")
for u in unknown:
    print("warning: " + u)
PY
}

cmd="${1:-}"; shift || true

case "$cmd" in
check)
    md=0; quiz=0
    while [[ "${1:-}" == --* ]]; do
        case "$1" in
            --md) md=1 ;;
            --quiz) quiz=1 ;;
            *) die "unknown flag: $1" ;;
        esac
        shift
    done
    [[ $# -ge 1 ]] || die "usage: check [--md] [--quiz] <body.raw> [must-have ...]"
    python3 -I - "$md" "$quiz" "$@" <<'PY'
import re, sys
md, quiz = sys.argv[1] == "1", sys.argv[2] == "1"
path, musts = sys.argv[3], sys.argv[4:]
text = open(path, encoding="utf-8").read()
fails, notes = [], []

if not text.strip():
    fails.append("output is empty (agy blocked a tool? check the prompt header)")
sinhala_lines = sum(1 for l in text.splitlines() if re.search("[\u0D80-\u0DFF]", l))
if sinhala_lines == 0:
    fails.append("no Sinhala text found")
dashes = len(re.findall("[\u2014\u2013]", text))
if dashes:
    fails.append(f"{dashes} em/en dash(es) found")

if not md:
    if "```" in text:
        fails.append("markdown code fence found (strip it)")
    allowed = {"h1","h2","h3","p","ul","ol","li","strong","em","code","pre","div",
               "table","thead","tbody","tr","th","td","br","a","sup","sub"}
    classes = {"box", "summary", "layout", "cols-1", "cols-2", "cols-3", "cols-1-2",
               "cols-2-1", "area", "wide", "c1", "c2", "c3", "c4", "flow", "step"}
    if quiz:
        allowed |= {"details", "summary"}
        classes.add("quiz")
    tags = re.findall(r"</?([a-zA-Z][a-zA-Z0-9]*)", text)
    bad = sorted(set(t.lower() for t in tags) - allowed)
    if bad:
        fails.append("tags not allowed: " + ", ".join(bad))
    for d in re.findall(r"<div[^>]*>", text):
        m = re.fullmatch(r'<div class="([a-z0-9 -]+)">', d)
        if not m or not set(m.group(1).split()) <= classes:
            fails.append(f"unexpected div: {d}")
    for block in re.findall(r"<pre[^>]*>(.*?)</pre>", text, re.S):
        if re.search(r"\+-{3,}|^\s*\|.*\|\s*$", block, re.M):
            fails.append("text-character diagram in <pre>; use a layout or flow diagram")
            break
    for kind in ("layout", "flow"):
        n = len(re.findall(rf'<div class="{kind}[ "]', text))
        if n:
            notes.append(f"{n} {kind} diagram(s)")
    if not re.search(r"<h1[\s>]", text):
        notes.append("no <h1> title")
    if '<div class="summary">' not in text:
        fails.append('no summary section (<div class="summary">)')
    if quiz:
        if '<div class="quiz">' not in text:
            fails.append('no quiz section (<div class="quiz">)')
        blocks = re.findall(r"<details\b[^>]*>(.*?)</details>", text, re.S)
        sections = len(re.findall(r"<h2[\s>]", text)) - 2  # minus Summary and Test yourself
        if len(blocks) < max(sections, 1):
            fails.append(f"only {len(blocks)} questions for {sections} sections (need one per section)")
        no_q = sum(1 for b in blocks if "<summary>" not in b)
        no_a = sum(1 for b in blocks if not re.sub(r"<summary>.*?</summary>", "", b, flags=re.S).strip())
        if no_q:
            fails.append(f"{no_q} question block(s) without <summary>")
        if no_a:
            fails.append(f"{no_a} question(s) without an answer")
        if re.search(r"<details[^>]*\bopen\b", text):
            fails.append("a question starts open; answers must start hidden")
        notes.append(f"{len(blocks)} questions, {sections} content sections")

for m in musts:
    if m not in text:
        fails.append(f"missing must-have: {m}")

print(f"bytes {len(text.encode())}, Sinhala lines {sinhala_lines}, must-haves {len(musts) - sum(1 for f in fails if f.startswith('missing'))}/{len(musts)}")
for n in notes:
    print("note:", n)
for f in fails:
    print("FAIL:", f)
print("ok" if not fails else "check failed")
sys.exit(1 if fails else 0)
PY
    ;;
build)
    [[ $# -ge 3 ]] || die "usage: build <body.raw> <out.html> <title> [sources.txt]"
    python3 -I - "$HERE/template.html" "$@" <<'PY'
import html, os, re, sys
tpl_path, body_path, out, title = sys.argv[1:5]
src_path = sys.argv[5] if len(sys.argv) > 5 else ""
body = open(body_path, encoding="utf-8").read().strip()
body = re.sub(r"^```[a-z]*\n|\n```$", "", body)
body = re.sub(r"<table\b", '<div class="table-wrap"><table', body)
body = body.replace("</table>", "</table></div>")
sources = ""
if src_path:
    links = []
    for line in open(src_path, encoding="utf-8"):
        line = line.strip()
        if not line or "|" not in line:
            continue
        label, url = (p.strip() for p in line.split("|", 1))
        links.append(f'<a href="{html.escape(url, quote=True)}">{html.escape(label)}</a>')
    if links:
        sources = '<div class="src">Sources: ' + " · ".join(links) + "</div>"
page = open(tpl_path, encoding="utf-8").read()
page = page.replace("{{TITLE}}", html.escape(title)).replace("{{SOURCES}}", sources).replace("{{BODY}}", body)
os.makedirs(os.path.dirname(os.path.abspath(out)), exist_ok=True)
open(out, "w", encoding="utf-8").write(page)
print("wrote", os.path.abspath(out))
PY
    ;;
shot)
    [[ $# -eq 2 ]] || die "usage: shot <page.html> <out-dir>"
    page="$(readlink -f "$1")"
    mkdir -p "$2"; outdir="$(cd "$2" && pwd)"

    # Chrome or Chromium: agent-browser's copy first, then common names and macOS.
    chrome=""
    for c in $(command ls -d "$HOME"/.agent-browser/browsers/chrome-*/chrome 2>/dev/null | sort -V -r) \
             google-chrome-stable google-chrome chromium chromium-browser \
             "/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"; do
        if command -v "$c" >/dev/null 2>&1 || [[ -x "$c" ]]; then chrome="$c"; break; fi
    done
    [[ -n "$chrome" ]] || die "no Chrome or Chromium found; install one, or skip the screenshots"
    shoot() { "$chrome" --headless=new --disable-gpu --no-sandbox --hide-scrollbars \
        --window-size="$1" --virtual-time-budget=3000 --screenshot="$2" "file://$3" >/dev/null 2>&1; }
    for w in 1366 390; do
        shoot "$w,900" "$outdir/shot-$w.png" "$page"
        echo "$outdir/shot-$w.png"
    done

    # Firefox engine (Zen or Firefox) can pick other fonts, so shoot it too when present.
    # A private profile keeps it away from any browser window that is already open.
    # Flatpak browsers need the folders shared in; the page's folder read-only, unless it
    # is the output folder itself (then read-only would stop the profile being written).
    mounts=(--filesystem="$outdir")
    pagedir="$(dirname "$page")"
    [[ "$pagedir" != "$outdir" ]] && mounts+=(--filesystem="$pagedir":ro)
    ff=()
    if command -v flatpak >/dev/null && flatpak info app.zen_browser.zen >/dev/null 2>&1; then
        ff=(flatpak run "${mounts[@]}" app.zen_browser.zen)
    elif command -v zen >/dev/null; then ff=(zen)
    elif command -v firefox >/dev/null; then ff=(firefox)
    elif command -v flatpak >/dev/null && flatpak info org.mozilla.firefox >/dev/null 2>&1; then
        ff=(flatpak run "${mounts[@]}" org.mozilla.firefox)
    fi
    if [[ ${#ff[@]} -gt 0 ]]; then
        to=(); command -v timeout >/dev/null && to=(timeout 90)
        mkdir -p "$outdir/ff-profile"
        for w in 1366 390; do
            rm -f "$outdir/ff-$w.png"
            "${to[@]}" "${ff[@]}" --headless --no-remote --profile "$outdir/ff-profile" \
                --window-size="$w,1200" --screenshot "$outdir/ff-$w.png" "file://$page" >/dev/null 2>&1 || true
            if [[ -s "$outdir/ff-$w.png" ]]; then echo "$outdir/ff-$w.png"
            else echo "note: Firefox-engine shot at $w px failed (${ff[*]})"; fi
        done
    fi

    # Whole page at phone width, every quiz answer opened, trimmed and cut into readable
    # parts. Needs uv (for Pillow); skipped without it.
    full="$page"
    if grep -q "<details" "$page"; then
        sed 's/<details>/<details open>/g' "$page" > "$outdir/.open-copy.html"
        full="$outdir/.open-copy.html"
    fi
    if command -v uv >/dev/null; then
        # Chrome cannot take one huge screenshot, so shoot the page in slices: each slice
        # shifts the page up with a small style. Stop at the first slice whose content
        # ends before its bottom edge (the end of the page), or after 10 slices.
        slice=12000; slices=()
        for ((off = 0; off < 10 * slice; off += slice)); do
            shifted="$outdir/.slice-$off.html"
            sed "s#</head>#<style>body{position:relative;top:-${off}px}</style></head>#" "$full" > "$shifted"
            shoot "390,$slice" "$outdir/.slice-$off.png" "$shifted"
            rm -f "$shifted"
            slices+=("$outdir/.slice-$off.png")
            done_yet="$(cd "$outdir" && uv run -q --with pillow python -I - "$outdir/.slice-$off.png" <<'PY'
import sys
from PIL import Image
im = Image.open(sys.argv[1]).convert("RGB"); w, h = im.size; px = im.load(); bg = px[0, h - 1]
end = next((y for y in range(h - 1, 0, -4) if any(px[x, y] != bg for x in range(0, w, 3))), 0)
print("yes" if end < h - 200 else "no")
PY
)"
            [[ "$done_yet" == "yes" ]] && break
        done
        height=$(( ${#slices[@]} * slice ))
        rm -f "$outdir"/full-390-part*.png
        (cd "$outdir" && uv run -q --with pillow python -I - "$outdir/full-390.png" "$height" "${slices[@]}" <<'PY'
import sys
from PIL import Image
path, height, files = sys.argv[1], int(sys.argv[2]), sys.argv[3:]
ims = [Image.open(f).convert("RGB") for f in files]
w = ims[0].width
im = Image.new("RGB", (w, sum(i.height for i in ims)))
y = 0
for i in ims:
    im.paste(i, (0, y)); y += i.height
im = im.crop((0, 0, w, min(im.height, height)))
h = im.height
px, bg, end = im.load(), im.getpixel((0, h - 1)), 0
for y in range(h - 1, 0, -4):
    if any(px[x, y] != bg for x in range(0, w, 3)):
        end = min(h, y + 40)
        break
part, top = 1, 0
while top < end:
    out = path.replace(".png", f"-part{part}.png")
    im.crop((0, top, w, min(end, top + 1800))).save(out)
    print(out)
    part, top = part + 1, top + 1800
PY
        )
        rm -f "${slices[@]}"
    else
        echo "note: uv not found, skipped the full-page shots"
    fi
    ;;
scan)
    [[ $# -ge 1 ]] || die "usage: scan <page.html> [--terms-file f] [term ...]"
    page="$1"; shift
    terms=()
    while [[ $# -gt 0 ]]; do
        if [[ "$1" == "--terms-file" ]]; then
            if [[ -f "${2:-}" ]]; then
                while IFS= read -r t; do [[ -n "${t// }" ]] && terms+=("$t"); done < "$2"
            else echo "note: no terms file at ${2:-?}; pass personal terms as arguments instead"; fi
            shift 2
        else terms+=("$1"); shift; fi
    done
    IFS=, read -r -a envterms <<< "$(read_config --get private_terms)"
    email="$(git config user.email 2>/dev/null || true)"
    python3 -I - "$page" "$HOME" "${USER:-$(id -un)}" "$(hostname 2>/dev/null || true)" "$email" \
        "${terms[@]}" "${envterms[@]}" <<'PY'
import re, sys
path, home, user, host, email = sys.argv[1:6]
extra = [t.strip() for t in sys.argv[6:] if t.strip()]
text = open(path, encoding="utf-8").read()
checks = []
if home:
    checks.append(("home folder path", re.escape(home)))
checks.append(("someone's home folder path", r"/(?:home|Users)/[A-Za-z0-9._-]+"))
if len(user) >= 3:
    checks.append(("your username", rf"\b{re.escape(user)}\b"))
if len(host) >= 3 and host not in ("localhost", "fedora", "ubuntu"):
    checks.append(("this computer's name", rf"\b{re.escape(host)}\b"))
if email:
    checks.append(("your git email", re.escape(email)))
checks.append(("an email address", r"[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}"))
checks.append(("a private IP address", r"\b(?:10|192\.168|172\.(?:1[6-9]|2\d|3[01]))(?:\.\d{1,3}){2,3}\b"))
checks.append(("something that looks like a key or token", r"\b(?:sk|pk|ghp|gho|xox[abp])[-_][A-Za-z0-9_-]{16,}\b"))
for term in dict.fromkeys(extra):
    checks.append((f"private term '{term}'", re.escape(term)))
print(f"checked: general patterns + {len(set(extra))} private term(s)")
found = 0
for label, pattern in checks:
    hits = sorted(set(m.group(0) for m in re.finditer(pattern, text, re.I)))
    if hits:
        found += 1
        print(f"FLAG: {label}: " + ", ".join(hits[:5]))
print("ok: nothing personal found" if not found else "check failed: remove these (or confirm with the user) before sharing")
sys.exit(1 if found else 0)
PY
    ;;
config)
    if [[ "${1:-}" == "--get" ]]; then read_config --get "${2:-}"
    else read_config | { IFS= read -r first; echo "$first"; column -t -s $'\t'; }; fi
    ;;
init)
    if [[ -e "$CONFIG_FILE" ]]; then echo "already exists: $CONFIG_FILE (not changed)"; exit 0; fi
    mkdir -p "$(dirname "$CONFIG_FILE")"
    cat > "$CONFIG_FILE" <<'EOF'
# kuppi settings. Every line is optional: delete or comment out a line to use the default.
# Override any setting for one run with KUPPI_<KEY>, for example KUPPI_WRITER=agent.

# Who writes the Sinhala: auto (agy when installed, otherwise the agent), agy, or agent.
writer = auto

# The agy model to use when agy writes.
agy_model = gemini-4-hydrogen-high

# Where pages are saved when they do not belong to the current project.
output_dir = ~/sinhala

# How shared pages are published: public or password.
share_access = public

# Words that must never appear in a shared page, comma separated
# (for example your name, your company, private folder or project names).
private_terms =

# Extra writing wishes added to every page, in plain English
# (for example: Keep pages short. Use cricket examples where they fit.)
style_notes =
EOF
    echo "created: $CONFIG_FILE"
    ;;
*)
    sed -n '2,16p' "${BASH_SOURCE[0]}"
    exit 2
    ;;
esac
