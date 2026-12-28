
#!/usr/bin/env bash

# PosDoF — ACM MMSys 2027
# Render trained Gaussian representations.

set -euo pipefail

usage() {
    echo "Usage:"
    echo "  bash scripts/render.sh METHOD SCENE MODEL N R"
    echo ""
    echo "Methods:"
    echo "  posdof     PosDoF"
    echo "  coverage   PosDoF with coverage-aware insertion"
    echo ""
    echo "Arguments:"
    echo "  SCENE      Prepared scene directory"
    echo "  MODEL      Trained model directory"
    echo "  N          Number of training views"
    echo "  R          Resolution argument"
    echo ""
    echo "Experimental settings:"
    echo "  Indoor:              R=8"
    echo "  Synthetic:           R=1"
    echo "  Sparse-view:         R=8"
    echo "  Positional ablation: R=8"
    echo "  DTU:                 Use recorded configuration"
}

if [[ $# -ne 5 ]]; then
    usage
    exit 1
fi

METHOD="$1"
SCENE="$2"
MODEL="$3"
N="$4"
R="$5"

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

if [[ ! -d "$SCENE" ]]; then
    echo "ERROR: Scene not found: $SCENE"
    exit 1
fi

if [[ ! -d "$MODEL" ]]; then
    echo "ERROR: Model not found: $MODEL"
    exit 1
fi

if [[ ! "$N" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERROR: Invalid training-view count: $N"
    exit 1
fi

if [[ ! "$R" =~ ^[1-9][0-9]*$ ]]; then
    echo "ERROR: Invalid resolution argument: $R"
    exit 1
fi

if [[ ! -f "$CODE/render.py" ]]; then
    echo "ERROR: Rendering implementation not found."
    exit 1
fi

SCENE="$(cd "$SCENE" && pwd)"
MODEL="$(cd "$MODEL" && pwd)"

PLY="$MODEL/point_cloud/iteration_7000/point_cloud.ply"

if [[ ! -s "$PLY" ]]; then
    echo "ERROR: Trained Gaussian representation not found."
    echo "Expected: $PLY"
    exit 1
fi

echo "========================================"
echo "PosDoF — Rendering"
echo "========================================"
echo "Method:          $METHOD"
echo "Scene:           $SCENE"
echo "Model:           $MODEL"
echo "Training views:  $N"
echo "Resolution:      $R"
echo "Iteration:       7000"
echo "========================================"

cd "$CODE"

python -u render.py \
    -s "$SCENE" \
    -m "$MODEL" \
    -r "$R" \
    --eval \
    --n_views "$N" \
    --iteration 7000 \
    --render_depth

echo "========================================"
echo "Rendering command completed."
echo "Output directory: $MODEL"
echo "========================================"
