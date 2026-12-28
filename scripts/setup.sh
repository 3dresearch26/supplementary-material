
#!/usr/bin/env bash

# PosDoF — ACM MMSys 2027
# Environment installation and dependency verification.

set -euo pipefail

usage() {
    echo "Usage:"
    echo "  bash scripts/setup.sh METHOD [ENV_NAME]"
    echo ""
    echo "Methods:"
    echo "  posdof     PosDoF"
    echo "  coverage   PosDoF with coverage-aware insertion"
}

if [[ $# -lt 1 || $# -gt 2 ]]; then
    usage
    exit 1
fi

METHOD="$1"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$METHOD" in
    posdof)
        CODE="$ROOT/code/PosDoF"
        ENV_NAME="${2:-posdof_artifact}"
        ;;
    coverage)
        CODE="$ROOT/code/Coverage"
        ENV_NAME="${2:-coverage_artifact}"
        ;;
    *)
        echo "ERROR: Unsupported method: $METHOD"
        exit 1
        ;;
esac

if ! command -v conda >/dev/null 2>&1; then
    echo "ERROR: Conda is not installed or available in PATH."
    exit 1
fi

if [[ ! -f "$CODE/environment.yml" ]]; then
    echo "ERROR: environment.yml not found."
    exit 1
fi

echo "========================================"
echo "PosDoF — Environment Setup"
echo "========================================"
echo "Method:      $METHOD"
echo "Environment: $ENV_NAME"
echo "Definition:  $CODE/environment.yml"
echo "========================================"

if conda env list --json | python -c '
import json
import os
import sys

envs = json.load(sys.stdin)["envs"]
name = sys.argv[1]

sys.exit(
    0 if any(
        os.path.basename(p) == name for p in envs
    ) else 1
)
' "$ENV_NAME"; then

    echo "ERROR: Environment already exists: $ENV_NAME"
    echo "Existing environments will not be modified."
    echo "Choose a different environment name."
    exit 1
fi

cd "$CODE"

conda env create \
    --name "$ENV_NAME" \
    --file environment.yml

echo ""
echo "========================================"
echo "Dependency Verification"
echo "========================================"

conda run --no-capture-output -n "$ENV_NAME" python - <<'PY'
import sys
import importlib

print("Python:", sys.version.split()[0])

required = [
    "torch",
    "torchvision",
    "numpy",
    "PIL",
    "diff_gaussian_rasterization",
    "simple_knn._C",
]

failed = []

for module in required:
    try:
        importlib.import_module(module)
        print("[OK]", module)
    except Exception as exc:
        print("[FAILED]", module, "-", str(exc))
        failed.append(module)

if failed:
    raise SystemExit(
        "Dependency verification failed: "
        + ", ".join(failed)
    )

import torch

print("")
print("PyTorch:", torch.__version__)
print("CUDA build:", torch.version.cuda)
print("CUDA available:", torch.cuda.is_available())

if torch.cuda.is_available():
    print("GPU count:", torch.cuda.device_count())
    print("GPU:", torch.cuda.get_device_name(0))
else:
    print(
        "WARNING: No accessible CUDA GPU. "
        "GPU execution must be verified separately."
    )

print("")
print("Dependency import checks passed.")
PY

echo ""
echo "========================================"
echo "Environment setup completed."
echo "========================================"
echo ""
echo "Activate using:"
echo "  conda activate $ENV_NAME"
