
#!/usr/bin/env bash

# PosDoF — ACM MMSys 2027
# End-to-end reproduction of RedRoom experiments.

set -euo pipefail

usage() {
    echo "Usage:"
    echo "  bash scripts/reproduce_redroom.sh METHOD SCENE OUTPUT CKPT N"
    echo ""
    echo "Methods:"
    echo "  posdof     PosDoF"
    echo "  coverage   PosDoF with coverage-aware insertion"
    echo ""
    echo "Arguments:"
    echo "  SCENE      Prepared RedRoom scene for the selected split"
    echo "  OUTPUT     Parent output directory"
    echo "  CKPT       FoundationStereo checkpoint"
    echo "  N          Training views: 12, 24, 36 or 58"
    echo ""
    echo "Fixed experimental settings:"
    echo "  Resolution argument: 8"
    echo "  Training iterations: 7000"
    echo "  Virtual views:       240"
}

if [[ $# -ne 5 ]]; then
    usage
    exit 1
fi

METHOD="$1"
SCENE="$2"
OUTPUT="$3"
CKPT="$4"
N="$5"

R=8

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

case "$METHOD" in
    posdof|coverage)
        ;;
    *)
        echo "ERROR: Unsupported method: $METHOD"
        exit 1
        ;;
esac

case "$N" in
    12|24|36|58)
        ;;
    *)
        echo "ERROR: Supported view counts are 12, 24, 36 and 58."
        exit 1
        ;;
esac

if [[ ! -d "$SCENE" ]]; then
    echo "ERROR: Prepared scene not found: $SCENE"
    exit 1
fi

if [[ ! -s "$CKPT" ]]; then
    echo "ERROR: FoundationStereo checkpoint not found."
    exit 1
fi

for SCRIPT in train.sh render.sh evaluate.sh inspect_ply.py; do
    if [[ ! -f "$ROOT/scripts/$SCRIPT" ]]; then
        echo "ERROR: Required script missing: $SCRIPT"
        exit 1
    fi
done

SCENE="$(cd "$SCENE" && pwd)"
CKPT="$(cd "$(dirname "$CKPT")" && pwd)/$(basename "$CKPT")"

mkdir -p "$OUTPUT"
OUTPUT="$(cd "$OUTPUT" && pwd)"

RUN_NAME="RedRoom_${N}_${METHOD}_7000"
MODEL="$OUTPUT/$RUN_NAME"
LOG="$OUTPUT/${RUN_NAME}.log"

if [[ -e "$MODEL" || -e "$LOG" ]]; then
    echo "ERROR: Experiment output or log already exists."
    echo "Existing results will not be overwritten."
    exit 1
fi

exec > >(tee "$LOG") 2>&1

echo "========================================"
echo "PosDoF — RedRoom Reproduction"
echo "========================================"
echo "Method:          $METHOD"
echo "Training views:  $N"
echo "Resolution:      $R"
echo "Iterations:      7000"
echo "Virtual views:   240"
echo "Scene:           $SCENE"
echo "Output:          $MODEL"
echo "========================================"

echo ""
echo "[1/3] Training"

bash "$ROOT/scripts/train.sh" \
    "$METHOD" "$SCENE" "$MODEL" "$CKPT" "$N" "$R"

echo ""
echo "[2/3] Rendering"

bash "$ROOT/scripts/render.sh" \
    "$METHOD" "$SCENE" "$MODEL" "$N" "$R"

echo ""
echo "[3/3] Quantitative evaluation"

bash "$ROOT/scripts/evaluate.sh" \
    "$METHOD" "$MODEL"

echo ""
echo "========================================"
echo "Reproduction completed successfully."
echo "========================================"
echo "Model: $MODEL"
echo "Log:   $LOG"
