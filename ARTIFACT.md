
# Artifact Evaluation — PosDoF

**PosDoF: Constraining Positional Freedom for Compact 3D Gaussian Splatting from Sparse Views**

ACM Multimedia Systems Conference (MMSys 2027)

## 1. Artifact Overview

This artifact accompanies PosDoF, a surface-constrained
3D Gaussian splatting framework for compact scene
reconstruction from sparse input views.

The artifact provides the proposed implementation,
coverage-aware extension, original image datasets,
camera partitions, experimental configurations,
quantitative measurements, and representation statistics.

The evaluation is organised into three pathways:

| Pathway | Objective | GPU required |
|:---|:---|:---:|
| A | Verify original experimental measurements | No |
| B | Render and evaluate pretrained representations | Yes |
| C | Reproduce training and evaluation | Yes |

Pathway A is currently available in this repository.
Pathways B and C additionally require the corresponding
prepared scenes and reconstruction assets.

## 2. Artifact Contents

| Component | Location |
|:---|:---|
| PosDoF implementation | [code/PosDoF](code/PosDoF/) |
| Coverage-aware implementation | [code/Coverage](code/Coverage/) |
| Supporting scripts | [scripts](scripts/) |
| Experimental configurations | [configs](configs/) |
| Original RedRoom camera partitions | [splits/RedRoom](splits/RedRoom/) |
| Experimental measurements | [results](results/) |
| Original image datasets | [Dataset release](https://github.com/3dresearch26/supplementary-material/releases/tag/dataset-v1) |
| Methodology and documentation | [README.md](README.md) |

The repository contains metadata for 70 experimental
runs.

| Experimental category | Runs |
|:---|---:|
| Indoor reconstruction | 15 |
| Synthetic reconstruction | 15 |
| Sparse-view reconstruction | 9 |
| Additional positional ablation | 1 |
| DTU reconstruction | 30 |
| **Total** | **70** |

The 58-view RedRoom configurations are included in
the indoor experiments and are not duplicated in
the sparse-view results.

## 3. Hardware and Software Requirements

### Result verification

Pathway A requires only:

- A standard desktop or laptop computer.
- Python 3 for optional numerical analysis.
- A CSV or JSON reader.

No GPU or model training is required.

### Rendering and training

Pathways B and C require:

- A CUDA-capable NVIDIA GPU.
- A compatible NVIDIA driver and CUDA toolkit.
- Python and Conda.
- PyTorch with CUDA support.
- The CUDA extensions required by the implementation.
- A compatible FoundationStereo checkpoint for training.
- Sufficient storage for the selected reconstruction assets.

The environment specifications are provided within the
corresponding implementation directories.

Execution time and hardware requirements depend on the
selected scene, Gaussian population, image resolution,
and computing environment.

## 4. Installation

Download the repository:

```bash
git clone --recursive \
    https://github.com/3dresearch26/supplementary-material.git

cd supplementary-material
```

### PosDoF environment

```bash
bash scripts/setup.sh posdof
conda activate posdof_artifact
```

### Coverage-aware environment

```bash
bash scripts/setup.sh coverage
conda activate coverage_artifact
```

The environment setup scripts are provided as installation
helpers. Compatibility with the local CUDA toolkit,
GPU driver, and compiled extensions must be maintained.

The original environment specifications are available in
the corresponding implementation directories.

## 5. Dataset and Model Acquisition

### Original image datasets

Download `PosDoF_Dataset.zip` from:

[Dataset release](https://github.com/3dresearch26/supplementary-material/releases/tag/dataset-v1)

The released dataset contains five indoor scenes and
five synthetic scenes, with fixed training and test
image partitions.

### Prepared reconstruction scenes

Training and pretrained model evaluation require
prepared SparseSurf-compatible scene directories
containing the corresponding camera registration
and geometric information.

Prepared scenes will be distributed separately,
subject to applicable redistribution conditions.

### Pretrained Gaussian representations

Selected pretrained representations will be distributed
separately from the source-code repository.

The corresponding model directory, camera configuration,
and prepared scene must be retained when evaluating
a pretrained representation.

### FoundationStereo checkpoint

Training requires a compatible FoundationStereo
checkpoint obtained from its original distribution.

The checkpoint is supplied explicitly to the training
wrapper. Third-party checkpoints remain subject to
their respective licensing conditions.

## 6. Pathway A — Original Result Verification

This pathway supports inspection of the original
experimental measurements without GPU-based training.

### 6.1 Aggregate measurements

The original experimental summaries are available in:

- [Main experiments — CSV](results/summary.csv)
- [Main experiments — JSON](results/summary.json)
- [DTU experiments — CSV](results/dtu/summary.csv)
- [DTU experiments — JSON](results/dtu/summary.json)

Each experimental directory contains:

| File | Description |
|:---|:---|
| `results.json` | Aggregate reconstruction quality measurements |
| `per_view.json` | Individual evaluation-view measurements |
| `cameras.json` | Camera parameters |
| `config.json` | Anonymised experimental configuration |
| `representation.json` | Gaussian count and exported PLY size |

The numerical measurements retain their original
precision. Identifying absolute paths in recorded
configurations have been replaced with portable
placeholders.

### 6.2 Representation compactness

The Gaussian-count reduction is computed as:

```math
R_G = 100\left(1-\frac{G_{\mathrm{PosDoF}}}
{G_{\mathrm{reference}}}\right).
```

The exported representation-size reduction is computed as:

```math
R_B = 100\left(1-\frac{B_{\mathrm{PosDoF}}}
{B_{\mathrm{reference}}}\right).
```

Gaussian counts and exported file sizes are distinct
measurements and should be interpreted according to
the corresponding representation format.

No post-training pruning or compression is applied
to the reported PosDoF Gaussian representations.

### 6.3 DTU verification example

The DTU metadata covers 15 scans and 30 reconstructions.

| Method | Total Gaussian count |
|:---|---:|
| SparseSurf | 19,645,761 |
| PosDoF | 16,905,305 |
| **Aggregate reduction** | **13.95%** |

The aggregate reduction can be independently verified:

```python
baseline = 19645761
posdof = 16905305

reduction = 100 * (1 - posdof / baseline)

print(f"Gaussian reduction: {reduction:.4f}%")
```

Expected output:

```text
Gaussian reduction: 13.9494%
```

The complete per-scan measurements are provided in
[results/dtu](results/dtu/).

DTU image-quality measurements correspond to input-view
reconstruction quality rather than independent
held-out novel-view evaluation.

## 7. Pathway B — Pretrained Model Evaluation

This pathway evaluates an existing trained Gaussian
representation without repeating training.

Activate the environment corresponding to the
selected implementation.

Define the experimental paths:

```bash
SCENE=/path/to/prepared/RedRoom
MODEL=/path/to/pretrained/RedRoom_PosDoF
N=58
R=8
```

The model directory must contain the final representation:

```text
point_cloud/iteration_7000/point_cloud.ply
```

Additional model configuration and camera files
required by the implementation must also be retained.

### 7.1 Rendering

```bash
bash scripts/render.sh \
    posdof "$SCENE" "$MODEL" "$N" "$R"
```

### 7.2 Quantitative evaluation

```bash
bash scripts/evaluate.sh posdof "$MODEL"
```

The evaluation pipeline reports PSNR, SSIM, LPIPS,
and AVGE using the corresponding implementation.

### 7.3 Representation inspection

```bash
python scripts/inspect_ply.py \
    "$MODEL/point_cloud/iteration_7000/point_cloud.ply"
```

The inspection script reports the Gaussian count
and exported representation size.

Rendering and evaluation may replace existing
rendered images or metric files within the selected
model directory. Use a separate working copy when
preserving the original downloaded assets.

## 8. Pathway C — Full Experimental Reproduction

### 8.1 Experimental settings

| Dataset or experiment | Iterations | Training resolution argument |
|:---|---:|---:|
| Indoor reconstruction | 7,000 | 8 |
| Synthetic reconstruction | 7,000 | 1 |
| RedRoom sparse-view reconstruction | 7,000 | 8 |
| RedRoom positional ablation | 7,000 | 8 |
| DTU reconstruction | 7,000 | Recorded configuration |

The reproduction wrappers accept the resolution
argument explicitly. Rendering should follow the
corresponding experimental configuration.

### 8.2 Recommended reproduction example

RedRoom with 12 training views provides a smaller
training-view configuration for evaluating PosDoF.

Use the prepared scene corresponding to the original
12-view camera partition.

```bash
SCENE=/path/to/prepared/RedRoom12
OUTPUT=/path/to/reproduction_outputs
CKPT=/path/to/foundationstereo_checkpoint
N=12
```

Activate the PosDoF environment:

```bash
conda activate posdof_artifact
```

Execute:

```bash
bash scripts/reproduce_redroom.sh \
    posdof "$SCENE" "$OUTPUT" "$CKPT" "$N"
```

The wrapper executes:

1. Gaussian training.
2. Rendering.
3. Quantitative evaluation.
4. Representation inspection through the supporting scripts.

The expected model directory is:

```text
RedRoom_12_posdof_7000/
```

The corresponding execution log is:

```text
RedRoom_12_posdof_7000.log
```

Existing experiment directories and logs are protected
against accidental overwriting by the reproduction wrapper.

### 8.3 Individual training and evaluation commands

For other prepared scenes, the individual wrappers
can be executed separately.

```bash
SCENE=/path/to/prepared_scene
MODEL=/path/to/new_model_directory
CKPT=/path/to/foundationstereo_checkpoint
N=58
R=8
```

Training:

```bash
bash scripts/train.sh \
    posdof "$SCENE" "$MODEL" "$CKPT" "$N" "$R"
```

Rendering:

```bash
bash scripts/render.sh \
    posdof "$SCENE" "$MODEL" "$N" "$R"
```

Evaluation:

```bash
bash scripts/evaluate.sh posdof "$MODEL"
```

For synthetic scenes, use `N=42` and `R=1`.

### 8.4 Coverage-aware reconstruction

Activate the coverage-aware environment:

```bash
conda activate coverage_artifact
```

Use the same prepared scene, camera partition,
and experimental settings, but select the coverage
implementation and a separate output directory.

```bash
MODEL=/path/to/new_coverage_model

bash scripts/train.sh \
    coverage "$SCENE" "$MODEL" "$CKPT" "$N" "$R"

bash scripts/render.sh \
    coverage "$SCENE" "$MODEL" "$N" "$R"

bash scripts/evaluate.sh coverage "$MODEL"
```

## 9. Experimental Protocol

### 9.1 Fixed camera partitions

The original RedRoom camera partitions are provided in:

[splits/RedRoom](splits/RedRoom/)

| Configuration | Training partition |
|:---|:---|
| 12 views | [train_12.txt](splits/RedRoom/train_12.txt) |
| 24 views | [train_24.txt](splits/RedRoom/train_24.txt) |
| 36 views | [train_36.txt](splits/RedRoom/train_36.txt) |
| 58 views | [train_58.txt](splits/RedRoom/train_58.txt) |
| Fixed test views | [test_fixed.txt](splits/RedRoom/test_fixed.txt) |

The same three held-out RedRoom test images are
retained across all four training densities.

The selected prepared scene must correspond to the
original experimental camera partition. Specifying
the number of training views alone does not guarantee
reproduction of the original camera selection.

### 9.2 Evaluation consistency

For comparable experimental results, preserve:

- Original camera partitions.
- Corresponding prepared scene representations.
- Scene-specific training-view counts.
- Original training resolution arguments.
- The 7,000-iteration training schedule.
- The provided rendering and metric implementations.
- Final Gaussian representations without additional
  post-training pruning or compression.

For indoor and synthetic experiments, held-out test
images must remain excluded from MVS reconstruction,
surface estimation, and Gaussian training.

### 9.3 Comparison methods

The artifact focuses on the proposed PosDoF framework
and its coverage-aware extension.

Original SparseSurf comparison measurements are
provided to support verification of the reported
representation compactness and reconstruction quality.

Other comparison methods discussed in the manuscript
should be obtained from their respective original
distributions where required.

The artifact does not claim to provide executable
reproduction wrappers for every external baseline
or positional ablation variant.

## 10. Expected Results and Numerical Consistency

The original experimental measurements provide the
reference for evaluating reproduced results.

Successful reproduction should consider:

- Reconstruction quality.
- Gaussian population.
- Exported representation size.
- Consistency of the reported comparative trends.

Gaussian splatting optimisation involves GPU-based
numerical operations. Differences in hardware,
software versions, and numerical execution may
produce variations in individual measurements.

Bitwise-identical trained representations are
not required to assess consistency with the
reported experimental findings.

Rendering throughput is hardware-dependent and
should only be compared under equivalent
measurement conditions.

## 11. Scope and Limitations

The original experimental metadata is available
for independent inspection.

The supporting installation and reproduction wrappers
are provided to simplify execution. End-to-end
validation of the packaged reproduction workflow
remains pending.

The prepared scenes and selected pretrained models
will be distributed separately.

The artifact does not redistribute every external
baseline implementation, exploratory experiment,
or intermediate training checkpoint.

The DTU evaluation does not include an independent
held-out novel-view test set.

## 12. Licensing

The source code is distributed under the terms of
the [MIT License](LICENSE), except where otherwise
specified.

Third-party implementations, dependencies, pretrained
checkpoints, and externally sourced datasets remain
subject to their respective licensing and
redistribution conditions.

## 13. Artifact Version and Anonymity

This repository is maintained anonymously during
the review and artifact preparation process.

A versioned artifact release and corresponding
asset locations will be provided upon finalisation.

Author information, institutional affiliations,
and formal citation metadata will be included
when de-anonymisation is permitted.

---

**PosDoF — Constraining Positional Freedom for Compact 3D Gaussian Splatting from Sparse Views**

ACM Multimedia Systems Conference (MMSys 2027)
