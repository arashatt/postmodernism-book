#!/usr/bin/env bash
# Entrypoint for the ketab-book image. Runs inside /book (bind-mounted).
# Subcommands: pdf (default) | lint | fix | clean | doctor | shell
set -euo pipefail

MAIN="${MAIN:-main}"   # override: docker run -e MAIN=other ...

say()  { printf '%s\n' "$*"; }
fail() { printf 'error: %s\n' "$*" >&2; exit 2; }

preflight() {
  [ -f "${MAIN}.tex" ] || fail "no ${MAIN}.tex in /book — did you mount the project? (-v \"\$PWD:/book\")"
  # The pre-fix class loads the standalone `perpage` package, which clashes
  # with bidi's zref-abspage on this TeX Live and dies with:
  #   ! LaTeX Error: Command \c@abspage already defined.
  # The shipped ketab.cls loads zref-perpage AFTER xepersian instead.
  if [ -f ketab.cls ] && [ "${SKIP_PREFLIGHT:-0}" != "1" ]; then
    if grep -Eq '^[[:space:]]*\\RequirePackage\{perpage\}' ketab.cls; then
      fail 'your ketab.cls is the PRE-FIX version: it loads \RequirePackage{perpage},
which fails in this image with "Command \c@abspage already defined".
Replace ketab.cls with the one shipped in this bundle (it uses
zref-perpage loaded after xepersian). To compile anyway: -e SKIP_PREFLIGHT=1'
    fi
  fi
}

case "${1:-pdf}" in
  pdf)
    preflight
    latexmk -xelatex -interaction=nonstopmode -halt-on-error "${MAIN}.tex"
    say "----------------------------------------------------------------"
    say "built: ${MAIN}.pdf"
    ;;

  lint|fix)
    mode="$1"; shift
    files=("$@")
    if [ ${#files[@]} -eq 0 ]; then
      mapfile -t files < <(ls ./*.tex 2>/dev/null || true)
    fi
    [ ${#files[@]} -gt 0 ] || fail "no .tex files to ${mode}"
    if [ "$mode" = fix ]; then
      python3 tools/persian-lint.py --fix "${files[@]}"
    else
      python3 tools/persian-lint.py "${files[@]}"
    fi
    ;;

  clean)
    latexmk -C "${MAIN}.tex" 2>/dev/null || true
    rm -f "${MAIN}.ind" "${MAIN}.idx" "${MAIN}.ilg"
    say "cleaned."
    ;;

  doctor)
    status=0
    say "== ketab-book doctor =="
    say "xelatex : $(xelatex --version 2>/dev/null | head -1 || echo MISSING)"
    say "latexmk : $(latexmk -v 2>/dev/null | head -1 || echo MISSING)"
    say "python3 : $(python3 --version 2>/dev/null || echo MISSING)"
    say ""
    say "-- TeX packages (kpsewhich) --"
    for sty in xepersian.sty bidi.sty bidipoem.sty zref-perpage.sty qrcode.sty; do
      if p=$(kpsewhich "$sty" 2>/dev/null) && [ -n "$p" ]; then
        say "ok      : $sty"
      else
        say "MISSING : $sty"; status=1
      fi
    done
    say ""
    say "-- fonts (fontconfig) --"
    for fam in "Amiri" "Gulzar" "EB Garamond Static"; do
      n=$(fc-list "$fam" 2>/dev/null | wc -l)
      if [ "$n" -gt 0 ]; then say "ok      : $fam ($n faces)"; else say "MISSING : $fam"; status=1; fi
    done
    say ""
    say "-- project files in /book --"
    for f in "${MAIN}.tex" ketab.cls .latexmkrc tools/persian-index.py tools/persian-lint.py; do
      if [ -f "$f" ]; then say "ok      : $f"; else say "MISSING : $f"; status=1; fi
    done
    if [ -f ketab.cls ] && grep -Eq '^[[:space:]]*\\RequirePackage\{perpage\}' ketab.cls; then
      say "WARNING : ketab.cls is the pre-fix version (standalone perpage) — 'pdf' will refuse; see preflight message"
      status=1
    fi
    say ""
    if [ "$status" -eq 0 ]; then say "all checks passed."; else say "problems found (see MISSING/WARNING above)."; fi
    exit "$status"
    ;;

  shell)
    exec bash
    ;;

  *)
    exec latexmk "$@"
    ;;
esac
