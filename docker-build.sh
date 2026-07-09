#!/usr/bin/env bash
# Entrypoint for the ketab-book image. Runs inside /book (bind-mounted).
set -euo pipefail

MAIN="${MAIN:-main}"   # override with -e MAIN=othername

case "${1:-pdf}" in
  pdf)
    # latexmk drives XeLaTeX; .latexmkrc swaps in the Persian index processor.
    latexmk -xelatex -interaction=nonstopmode -halt-on-error "${MAIN}.tex"
    echo "----------------------------------------------------------------"
    echo "built: ${MAIN}.pdf"
    ;;

  lint)
    shift
    files=("$@")
    if [ ${#files[@]} -eq 0 ]; then
      # default: every .tex except the class/config
      mapfile -t files < <(ls ./*.tex 2>/dev/null || true)
    fi
    python3 tools/persian-lint.py "${files[@]}"
    ;;

  fix)
    shift
    files=("$@")
    if [ ${#files[@]} -eq 0 ]; then
      mapfile -t files < <(ls ./*.tex 2>/dev/null || true)
    fi
    python3 tools/persian-lint.py --fix "${files[@]}"
    ;;

  clean)
    latexmk -C "${MAIN}.tex" || true
    rm -f "${MAIN}.ind" "${MAIN}.idx" "${MAIN}.ilg"
    echo "cleaned."
    ;;

  shell)
    exec bash
    ;;

  *)
    # pass anything else straight to latexmk (e.g. a different target)
    exec latexmk "$@"
    ;;
esac
