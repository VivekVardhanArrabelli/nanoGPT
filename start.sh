#!/usr/bin/env bash
set -euo pipefail

echo "=== Environment Info ==="
python --version || true
python - <<'PY'
import os, torch
print('CUDA available:', torch.cuda.is_available())
print('CUDA_VISIBLE_DEVICES:', os.environ.get('CUDA_VISIBLE_DEVICES'))
PY

# Default training command (can be overridden via TRAIN_CMD env var)
: "${TRAIN_CMD:=python train.py config/train_shakespeare_char.py}"

# Optionally prepare a small dataset (default: shakespeare_char)
DATASET="${DATASET:-shakespeare_char}"
PREP_SCRIPT="data/${DATASET}/prepare.py"
if [[ -f "$PREP_SCRIPT" ]]; then
  echo "=== Preparing dataset: $DATASET ==="
  python "$PREP_SCRIPT"
else
  echo "No prepare script found at $PREP_SCRIPT; skipping data prep"
fi

echo "=== Starting training ==="
echo "$TRAIN_CMD"
exec bash -lc "$TRAIN_CMD"
