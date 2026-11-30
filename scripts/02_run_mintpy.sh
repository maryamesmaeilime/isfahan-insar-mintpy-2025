#!/usr/bin/env bash
# Load HyP3 products, check the stack, then run the full MintPy workflow.
# Run from the folder that contains your template (e.g. ~/isfahan/mintpy).
# Prerequisite: HyP3 zips unzipped into ~/isfahan/hyp3/  (for f in *.zip; do unzip -n "$f"; done)
set -euo pipefail
TEMPLATE="${1:-isfahan.txt}"

rm -rf inputs   # only needed if you loaded before
smallbaselineApp.py "$TEMPLATE" --dostep load_data

# Quick checks: dimensions, network connectivity, reference point inside the crop
info.py inputs/ifgramStack.h5
plot_network.py inputs/ifgramStack.h5
view.py inputs/ifgramStack.h5 coherence-1

# Full processing
smallbaselineApp.py "$TEMPLATE"
