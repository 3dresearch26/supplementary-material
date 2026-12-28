
#!/usr/bin/env bash

# PosDoF — ACM MMSys 2027
# Training wrapper for the original experimental configuration.

set -euo pipefail

usage() {
    echo "Usage:"
    echo "  bash scripts/train.sh METHOD SCENE MODEL CKPT N R"
    echo ""
    echo "Methods:"
    echo "  posdof     PosDoF"
    echo "  coverage   PosDoF with coverage-aware insertion"
    echo ""
    echo "Arguments:"
    echo "  SCENE      Prepared SparseSurf scene"
    echo "  MODEL      Output model directory"
    echo "  CKPT       FoundationStereo checkpoint"
    echo "  N          Number of training views"
    echo "  R          Resolution argument"
    echo ""
    echo "Original experimental settings:"
    echo "  Indoor:              R=8"
    echo "  Synthetic:           R=1"
    echo "  Sparse-view:         R=8"
    echo "  Positional ablation: R=8"
    echo "  DTU:                 Use recorded configuration"
}

if [[ $# -ne 6 ]]; then
    usage
    exit 1
fi

METHOD="$1"
SCENE="$2"
MODEL="$3"
CKPT="$4"
N="$5"
R="$6"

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
    echo "ERROR: Prepared scene not found: $SCENE"
    exit 1
fi

if [[ ! -f "$CKPT" ]]; then
    echo "ERROR: Checkpoint not found: $CKPT"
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

if [[ ! -f "$CODE/train.py" ]]; then
    echo "ERROR: Training implementation not found."
    exit 1
fi

SCENE="$(cd "$SCENE" && pwd)"

CKPT="$(cd "$(dirname "$CKPT")" && pwd)/$(basename "$CKPT")"

MODEL="$(python -c \
    'import os,sys; print(os.path.abspath(sys.argv[1]))' \
    "$MODEL")"

if [[ -e "$MODEL" ]]; then
    echo "ERROR: Output path already exists: $MODEL"
    echo "Choose a new output directory."
    exit 1
fi

echo "========================================"
echo "PosDoF — Training"
echo "========================================"
echo "Method:          $METHOD"
echo "Scene:           $SCENE"
echo "Output:          $MODEL"
echo "Training views:  $N"
echo "Resolution:      $R"
echo "Iterations:      7000"
echo "Virtual views:   240"
echo "========================================"

cd "$CODE"

python -u train.py \
    -s "$SCENE" \
    -m "$MODEL" \
    -r "$R" \
    --eval \
    --n_views "$N" \
    --iterations 7000 \
    --test_iterations 7000 \
    --save_iterations 7000 \
    --total_virtual_num 240 \
    --foundation_stereo_ckpt "$CKPT"

PLY="$MODEL/point_cloud/iteration_7000/point_cloud.ply"

if [[ ! -s "$PLY" ]]; then
    echo "ERROR: Final Gaussian representation not found."
    exit 1
fi

echo "========================================"
echo "Training completed successfully."
echo "Final representation: $PLY"
echo "========================================"

python "$ROOT/scripts/inspect_ply.py" "$PLY"
