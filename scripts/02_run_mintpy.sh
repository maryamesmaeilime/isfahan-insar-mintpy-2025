#!/usr/bin/env bash
# Usage: bash /path/to/repo/scripts/02_run_mintpy.sh [template]
set -euo pipefail

TEMPLATE="${1:-isfahan.txt}"
if [[ ! -f "$TEMPLATE" ]]; then
  printf 'Template not found: %s\n' "$TEMPLATE" >&2
  exit 1
fi

smallbaselineApp.py "$TEMPLATE" --dostep load_data

info.py inputs/ifgramStack.h5
plot_network.py inputs/ifgramStack.h5
view.py inputs/ifgramStack.h5 coherence-1

echo "Review the crop, network connectivity, and reference pixel before continuing."
echo "A coherence mask does not resolve gaps between disconnected date groups."

answer=""
read -r -p "Run the full MintPy workflow? [y/N] " answer || true
case "$answer" in
  y|Y|yes|YES) smallbaselineApp.py "$TEMPLATE" ;;
  *) echo "Stopped after loading and inspection." ;;
esac
