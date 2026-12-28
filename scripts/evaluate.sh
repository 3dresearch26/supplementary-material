
#!/usr/bin/env bash

# PosDoF — ACM MMSys 2027
# Quantitative evaluation of trained Gaussian representations.

set -euo pipefail

usage() {
    echo "Usage:"
    echo "  bash scripts/evaluate.sh METHOD MODEL"
    echo ""
    echo "Methods:"
    echo "  posdof     PosDoF"
    echo "  coverage   PosDoF with coverage-aware insertion"
    echo ""
    echo "Arguments:"
    echo "  MODEL      Model directory containing rendered images"
}

if [[ $# -ne 2 ]]; then
    usage
    exit 1
fi

METHOD="$1"
MODEL="$2"

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$METHOD" in
    posdof)
        CODE="$ROOT/code/PosDoF"
        ;;
    coverage)
        CODE="$ROOT/code/Coverage"
        ;;
    *)
        echo "ERROR: Unknown method: $METHOD"
        usage
        exit 1
        ;;
esac

if [[ ! -d "$MODEL" ]]; then
    echo "ERROR: Model directory not found: $MODEL"
    exit 1
fi

if [[ ! -f "$CODE/metrics.py" ]]; then
    echo "ERROR: Evaluation implementation not found."
    exit 1
fi

MODEL="$(cd "$MODEL" && pwd)"

PLY="$MODEL/point_cloud/iteration_7000/point_cloud.ply"

if [[ ! -s "$PLY" ]]; then
    echo "ERROR: Gaussian representation not found: $PLY"
    exit 1
fi

if [[ ! -d "$MODEL/test" ]]; then
    echo "ERROR: Test rendering directory not found."
    echo "Run scripts/render.sh before evaluation."
    exit 1
fi

echo "========================================"
echo "PosDoF — Quantitative Evaluation"
echo "========================================"
echo "Method:    $METHOD"
echo "Model:     $MODEL"
echo "Iteration: 7000"
echo "========================================"

cd "$CODE"

python -u metrics.py -m "$MODEL"

echo ""
echo "========================================"
echo "Gaussian Representation Statistics"
echo "========================================"

python "$ROOT/scripts/inspect_ply.py" "$PLY"

echo ""
echo "========================================"
echo "Evaluation command completed."
echo "Model directory: $MODEL"
echo "========================================"

for FILE in results.json per_view.json; do
    if [[ -s "$MODEL/$FILE" ]]; then
        echo "Available results: $MODEL/$FILE"
    fi
done
