#!/usr/bin/env bash
# Launch the PhD defense in pdfpc.
#   ./present.sh            -> presenter console + projector (two screens)
#   ./present.sh single     -> audience view only, on this screen (-S -s)
#   ./present.sh swap       -> two screens, presenter/projector swapped
# Extra arguments are passed through to pdfpc.
set -euo pipefail
cd "$(dirname "$0")"

PDF=presentation.pdf
[ -f "$PDF" ] || { echo "$PDF not found; build it first."; exit 1; }

mode="${1:-dual}"; [ $# -gt 0 ] && shift
case "$mode" in
  dual)   exec pdfpc "$@" "$PDF" ;;
  single) exec pdfpc -S -s "$@" "$PDF" ;;
  swap)   exec pdfpc -s "$@" "$PDF" ;;
  *) echo "Usage: $0 [dual|single|swap] [pdfpc options]"; exit 1 ;;
esac
