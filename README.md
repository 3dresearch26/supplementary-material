# PosDoF: Constraining Positional Freedom for Compact 3D Gaussian Splatting from Sparse Views

![Conference](https://img.shields.io/badge/ACM-MMSys%202027-173651)
![License](https://img.shields.io/badge/License-MIT-00675D)
![Framework](https://img.shields.io/badge/Framework-PyTorch-EE4C2C)
![Implementation](https://img.shields.io/badge/Implementation-3D%20Gaussian%20Splatting-10548F)
![Dataset](https://img.shields.io/badge/Dataset-Available-00675D)

This repository contains the implementation, datasets, and supplementary experimental materials accompanying **PosDoF**, a surface-constrained Gaussian splatting framework for compact scene reconstruction from sparse input views.

PosDoF restricts the positional degrees of freedom of Gaussian centres using local surface geometry obtained from multi-view stereo (MVS). The framework constrains positional optimisation along surface-normal directions while retaining the underlying Gaussian representation, appearance optimisation, and rendering formulation.

A coverage-aware extension is additionally provided to introduce surface-supported Gaussians in regions that remain insufficiently represented during optimisation.


## Artifact Evaluation

Detailed installation, result verification, pretrained
model evaluation, and experimental reproduction
instructions are provided in [ARTIFACT.md](ARTIFACT.md).

The original experimental measurements for 70 runs
are available in [results/](results/).


## Table of Contents

- [Artifact Overview](#artifact-overview)
- [Repository Structure](#repository-structure)
- [Dataset](#dataset)
- [PosDoF Implementation](#posdof-implementation)
- [Coverage-Aware Implementation](#coverage-aware-implementation)
- [Environment and Dependencies](#environment-and-dependencies)
- [Scene Preparation](#scene-preparation)
- [Training](#training)
- [Rendering](#rendering)
- [Quantitative Evaluation](#quantitative-evaluation)
- [Coverage-Aware Reconstruction](#coverage-aware-reconstruction)
- [Sparse-View Experiments](#sparse-view-experiments)
- [DTU Evaluation](#dtu-evaluation)
- [Experimental Protocol](#experimental-protocol)
- [Experimental Assets](#experimental-assets)
- [Reproducibility](#reproducibility)
- [License](#license)
- [Anonymous Artifact Evaluation](#anonymous-artifact-evaluation)

## Artifact Overview

The artifact is intended to support independent verification and reproduction of the experimental findings reported in the accompanying paper.

Three complementary evaluation pathways are considered.

| Evaluation pathway | Description | GPU required |
|:---|:---|:---:|
| Result verification | Inspect original quantitative measurements, Gaussian counts, representation sizes, and reported comparisons. | No |
| Pretrained model evaluation | Render existing Gaussian representations and independently evaluate reconstruction quality. | Yes, for rendering |
| Full reproduction | Train and evaluate the proposed framework using the original experimental configurations and camera partitions. | Yes |

The repository currently provides the implementation, original image dataset, fixed RedRoom camera partitions and metadata for 70 experimental runs (40 main experiments and 30 DTU experiments). Prepared scenes and selected pretrained representations are pending separate release. Full reproduction and pretrained evaluation remain subject to availability of those assets and validation of the reproduction commands.

## Repository Structure

```text
supplementary-material/
├── code/
│   ├── PosDoF/
│   └── Coverage/
├── scripts/
├── configs/
├── splits/
│   └── RedRoom/
├── results/
│   ├── indoor/
│   ├── synthetic/
│   ├── sparse_views/
│   ├── ablations/
│   ├── dtu/
│   ├── summary.csv
│   └── summary.json
├── LICENSE
└── README.md
```

The original image dataset is distributed separately through the [`dataset-v1` GitHub Release](https://github.com/3dresearch26/supplementary-material/releases/tag/dataset-v1).

## Dataset

The released image dataset contains five real indoor scenes and five synthetic scenes with fixed training and test partitions.

### Download

The complete released image dataset is available at:

**[Download PosDoF_Dataset.zip](https://github.com/3dresearch26/supplementary-material/releases/tag/dataset-v1)**

Download `PosDoF_Dataset.zip` from the release assets and extract it to the desired dataset directory.

### Dataset Organization

```text
PosDoF_Dataset/
├── Real/
│   ├── RedRoom/
│   │   ├── train/
│   │   └── test/
│   ├── GreenRoom/
│   │   ├── train/
│   │   └── test/
│   ├── OrangeRoom/
│   │   ├── train/
│   │   └── test/
│   ├── PurpleRoom/
│   │   ├── train/
│   │   └── test/
│   └── YellowRoom/
│       ├── train/
│       └── test/
└── Synthetic/
    ├── Room/
    │   ├── train/
    │   └── test/
    ├── Lounge/
    │   ├── train/
    │   └── test/
    ├── Office/
    │   ├── train/
    │   └── test/
    ├── Cafe/
    │   ├── train/
    │   └── test/
    └── Gallery/
        ├── train/
        └── test/
```

### Real Indoor Scenes

| Scene | Training images | Test images | Total |
|:---|---:|---:|---:|
| RedRoom | 58 | 3 | 61 |
| GreenRoom | 58 | 3 | 61 |
| OrangeRoom | 58 | 3 | 61 |
| PurpleRoom | 57 | 3 | 60 |
| YellowRoom | 58 | 3 | 61 |
| **Total** | **289** | **15** | **304** |

### Synthetic Scenes

| Scene | Training images | Test images | Total |
|:---|---:|---:|---:|
| Room | 42 | 6 | 48 |
| Lounge | 42 | 6 | 48 |
| Office | 42 | 6 | 48 |
| Cafe | 42 | 6 | 48 |
| Gallery | 42 | 6 | 48 |
| **Total** | **210** | **30** | **240** |

The released dataset contains 544 images, comprising 499 training images and 45 fixed test images.

### Training and Test Partitions

The fixed test images are excluded from MVS reconstruction, surface/depth estimation, and Gaussian training. They are reserved exclusively for evaluation.

The provided training and test partitions should be preserved when reproducing the experiments. Randomly generating new partitions or incorporating held-out images into reconstruction changes the experimental protocol and may produce results that are not directly comparable with those reported in the paper.

## PosDoF Implementation

The PosDoF implementation is provided in [`code/PosDoF/`](code/PosDoF/).

SparseSurf optimises a Gaussian centre as a free three-dimensional parameter. PosDoF associates Gaussian $`i`$ with an MVS surface anchor $`\mathbf{a}_i`$ and a unit surface normal $`\mathbf{n}_i`$, restricting its admissible centre positions to the anchor-normal line:

```math
\mathcal{C}_i =
\left\{
\mathbf{a}_i + d\mathbf{n}_i
\mid d \in \mathbb{R}
\right\}.
```

The Gaussian centre remains a three-dimensional optimisable parameter. For the positional gradient $`\mathbf{g}_i`$, PosDoF constructs the normal-direction projector:

```math
\mathbf{P}_i =
\mathbf{n}_i\mathbf{n}_i^{\top}.
```

The normal component of the positional gradient is retained through:

```math
\mathbf{g}_i
\leftarrow
\mathbf{P}_i\mathbf{g}_i.
```

Following the optimiser step, the Gaussian centre is projected back onto its anchor-normal line:

```math
\mathbf{x}_i
\leftarrow
\mathbf{a}_i +
\mathbf{P}_i
\left(\mathbf{x}_i-\mathbf{a}_i\right).
```

The positional constraint acts exclusively on the Gaussian centre. Scale, rotation, opacity, spherical-harmonic coefficients, rasterisation, and the SparseSurf loss terms retain the underlying SparseSurf formulation.

SparseSurf's image-space densification criterion is retained. When densification creates a child Gaussian, its positional handling remains consistent with the surface-constrained representation.

PosDoF does not introduce a Gaussian-count regularisation term, an additional pruning rule, or a predefined Gaussian population target.

## Coverage-Aware Implementation

The coverage-aware extension is provided in [`code/Coverage/`](code/Coverage/).

The extension supplements the existing densification process by introducing surface-supported Gaussians in regions where the current representation provides insufficient coverage.

For pixel $`u`$, the mean RGB reconstruction residual is defined as:

```math
E_{\mathrm{rgb}}(u) =
\frac{1}{3}
\sum_{c=1}^{3}
\left|
I_c(u)-\widehat{I}_c(u)
\right|.
```

Using the accumulated rendered opacity $`\alpha(u)`$, the coverage-deficit score is computed as:

```math
S(u) =
E_{\mathrm{rgb}}(u)
\left[1-\alpha(u)\right].
```

Candidate selection uses an adaptive interquartile-range threshold:

```math
\tau =
Q_3 + 1.5\left(Q_3-Q_1\right),
```

where $`Q_1`$ and $`Q_3`$ denote the first and third quartiles, respectively.

Pixels with sufficiently high coverage-deficit scores and valid stereo depth are considered as candidates for additional Gaussian support. Candidate geometry is obtained from the available stereo/depth information and transformed into the scene coordinate system before insertion.

The two components address different aspects of reconstruction:

| Component | Function |
|:---|:---|
| **PosDoF** | Constrains positional optimisation using local surface geometry. |
| **Coverage-aware insertion** | Introduces additional Gaussian support in under-represented image regions. |

The coverage-aware implementation retains the PosDoF positional constraint while extending the Gaussian insertion process.

## Environment and Dependencies

The implementation requires a CUDA-capable GPU for training and rendering.

Each implementation contains its environment specification and associated source dependencies.

### PosDoF Environment

From the repository root:

```bash
cd code/PosDoF
conda env create -f environment.yml
conda activate sparsesurf_bw
```

The environment specification should be consulted for the required Python, PyTorch, CUDA-related packages, and other software dependencies.

### Coverage-Aware Environment

The coverage-aware implementation is available under:

```bash
cd code/Coverage
```

Use the corresponding environment specification and dependencies provided in that directory.

### FoundationStereo Checkpoint

The training pipeline requires a FoundationStereo checkpoint.

The checkpoint location is supplied using:

```text
--foundation_stereo_ckpt
```

The checkpoint must be obtained separately from the corresponding FoundationStereo distribution and used in accordance with its associated licensing conditions.

### Environment Considerations

The CUDA toolkit, GPU driver, PyTorch installation, and compiled CUDA extensions must be compatible.

The environment and dependency configurations should be preserved when reproducing the experiments. Results obtained using different software versions or hardware configurations may exhibit numerical or execution-time differences.

## Scene Preparation

The released image dataset provides the original fixed training and test partitions.

The training pipeline expects a SparseSurf-prepared scene containing the camera registration and geometric information required by the underlying reconstruction framework.

The original image dataset and the prepared scene representation are distinct experimental assets.

| Asset | Purpose |
|:---|:---|
| Original training images | Input photographs for reconstruction. |
| Fixed test images | Held-out image-quality evaluation. |
| Camera registration | Camera intrinsics and extrinsics required by the reconstruction pipeline. |
| MVS geometry | Surface information used during Gaussian initialisation and optimisation. |
| Surface anchors and normals | Local geometric support for the PosDoF positional constraint. |

The released test images must not be included in MVS reconstruction, surface/depth estimation, or Gaussian training.

After preparing a scene from the corresponding training images, define the following paths:

```bash
SCENE=/path/to/prepared_scene
MODEL=/path/to/output_model
CKPT=/path/to/foundationstereo_checkpoint
```

The variables have the following meanings:

| Variable | Description |
|:---|:---|
| `SCENE` | Path to the prepared SparseSurf scene. |
| `MODEL` | Output directory for the trained Gaussian representation. |
| `CKPT` | Path to the FoundationStereo checkpoint. |
| `N` | Number of training views used for reconstruction. |

Prepared scene assets will be included in the finalized artifact release, subject to the applicable redistribution conditions.

## Training

### Training Configuration

The experiments use a 7,000-iteration training schedule.

| Parameter | Value |
|:---|:---|
| Training iterations | 7,000 |
| Evaluation iteration | 7,000 |
| Model-saving iteration | 7,000 |
| Indoor training resolution argument | `8` |
| Synthetic training resolution argument | `1` |
| Sparse-view and positional ablation training resolution argument | `8` |
| Total virtual views parameter | `240` |
| Training-view count | Scene-dependent |
| Evaluation mode | Enabled |

### PosDoF Training

Enter the PosDoF implementation directory from the repository root:

```bash
cd code/PosDoF
```

Define the prepared scene, output directory, FoundationStereo checkpoint, and number of training views.

For example, for the complete RedRoom training partition:

```bash
SCENE=/path/to/prepared/RedRoom
MODEL=/path/to/output/RedRoom_PosDoF
CKPT=/path/to/foundationstereo_checkpoint
N=58
R=8
```

Train the model using:

```bash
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
```

Use `R=8` for indoor and sparse-view experiments and `R=1` for synthetic experiments. The recorded per-run configurations in `results/` take precedence over draft configuration templates and supporting scripts, which are pending validation.

### Scene-Specific Training Views

| Dataset | Scene | `N` |
|:---|:---|---:|
| Real | RedRoom | 58 |
| Real | GreenRoom | 58 |
| Real | OrangeRoom | 58 |
| Real | PurpleRoom | 57 |
| Real | YellowRoom | 58 |
| Synthetic | Room | 42 |
| Synthetic | Lounge | 42 |
| Synthetic | Office | 42 |
| Synthetic | Cafe | 42 |
| Synthetic | Gallery | 42 |

### Training Output

The final Gaussian representation is saved under the specified model directory:

```text
MODEL/
└── point_cloud/
    └── iteration_7000/
        └── point_cloud.ply
```

The final PLY file contains the Gaussian representation used for rendering and representation-size analysis.

The complete model directory should be retained when reproducing the rendering and evaluation experiments, as additional configuration and camera information may be required by the evaluation pipeline.

## Rendering

Render the trained representation using the corresponding prepared scene and model directory. Set `RENDER_R` to the original evaluation resolution argument before executing the command. The recorded training resolution is verified, but the original rendering argument is not yet independently confirmed; the rendering commands below are templates rather than validated exact reproduction commands.

```bash
python -u render.py \
    -s "$SCENE" \
    -m "$MODEL" \
    -r "$RENDER_R" \
    --eval \
    --n_views "$N" \
    --iteration 7000 \
    --render_depth
```

The rendering configuration and camera partition should remain consistent with those used during training.

The same rendering pipeline is used for the proposed method and the coverage-aware variant.

Pretrained representations, once released, can be evaluated using the corresponding prepared scenes and model configurations without repeating Gaussian training.

## Quantitative Evaluation

After rendering, execute:

```bash
python metrics.py -m "$MODEL"
```

The evaluation pipeline reports the following image-quality metrics:

| Metric | Description | Preferred direction |
|:---|:---|:---:|
| PSNR | Peak Signal-to-Noise Ratio | Higher |
| SSIM | Structural Similarity Index | Higher |
| LPIPS | Learned Perceptual Image Patch Similarity | Lower |
| AVGE | Average error metric used in the evaluation pipeline | Lower |

The metric implementation provided with the artifact should be used to maintain consistency with the reported experiments.

### Original Experimental Results

| Experiment | Runs | Results |
|:---|---:|:---|
| Indoor | 15 | [Results](results/indoor/) |
| Synthetic | 15 | [Results](results/synthetic/) |
| Sparse views | 9 | [Results](results/sparse_views/) |
| Positional ablation | 1 | [Results](results/ablations/) |
| DTU | 30 | [Results](results/dtu/) |
| **Total** | **70** | |

The 58-view RedRoom runs are included in the indoor group. Aggregate summaries are available as [main CSV](results/summary.csv), [main JSON](results/summary.json), [DTU CSV](results/dtu/summary.csv), and [DTU JSON](results/dtu/summary.json).

Each run includes `results.json` (aggregate metrics), `per_view.json` (per-view metrics), `cameras.json` (camera parameters), `config.json` (recorded configuration with identifying paths replaced by placeholders), and `representation.json` (Gaussian count and exact PLY size). Numerical measurements retain their original precision. These metadata files permit CPU-only inspection and calculation of comparative statistics; independent rendering and metric recomputation require the corresponding reconstruction assets.

### Representation Size

Representation compactness is evaluated using the final Gaussian population and the exported PLY representation.

The final representation is obtained from:

```text
point_cloud/iteration_7000/point_cloud.ply
```

For a conventional Gaussian PLY representation, the vertex count corresponds to the number of stored Gaussians.

The Gaussian-count reduction relative to a reference method is computed as:

```math
R_G =
100
\left(
1-\frac{G_{\mathrm{PosDoF}}}
{G_{\mathrm{reference}}}
\right),
```

where $`G_{\mathrm{PosDoF}}`$ and $`G_{\mathrm{reference}}`$ denote the Gaussian counts of PosDoF and the corresponding reference method, respectively.

Similarly, the relative reduction in exported representation size can be computed as:

```math
R_B =
100
\left(
1-\frac{B_{\mathrm{PosDoF}}}
{B_{\mathrm{reference}}}
\right),
```

where $`B`$ denotes the exported representation size in bytes.

Gaussian counts and exported file sizes are distinct measurements and should not be used interchangeably when comparing methods with different representation formats.

No post-training pruning or compression is applied when reporting the Gaussian counts of PosDoF.

## Coverage-Aware Reconstruction

The coverage-aware variant uses the same prepared scene, fixed camera partition, training schedule, and evaluation protocol.

Enter the Coverage implementation directory from the repository root:

```bash
cd code/Coverage
```

Define the experimental paths:

```bash
SCENE=/path/to/prepared_scene
MODEL=/path/to/coverage_output_model
CKPT=/path/to/foundationstereo_checkpoint
N=58
R=8
```

Set `N` according to the selected scene and `R=8` for indoor experiments or `R=1` for synthetic experiments. Set `RENDER_R` separately as described in the Rendering section.

### Training

```bash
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
```

### Rendering

```bash
python -u render.py \
    -s "$SCENE" \
    -m "$MODEL" \
    -r "$RENDER_R" \
    --eval \
    --n_views "$N" \
    --iteration 7000 \
    --render_depth
```

### Evaluation

```bash
python metrics.py -m "$MODEL"
```

The coverage-aware variant should be evaluated using the same camera configuration and image-quality evaluation pipeline as the corresponding PosDoF reconstruction.

## Sparse-View Experiments

The RedRoom sparse-view experiments evaluate reconstruction under four training-view configurations.

| Configuration | Training views | Fixed test views |
|:---|---:|---:|
| RedRoom-12 | 12 | 3 |
| RedRoom-24 | 24 | 3 |
| RedRoom-36 | 36 | 3 |
| RedRoom-58 | 58 | 3 |

The same three fixed RedRoom test images are retained across all four training densities.

The number of training views is specified through:

```text
--n_views
```

For example, the 12-view configuration uses:

```bash
N=12
```

The exact training-view selection and corresponding scene-preparation protocol must also be preserved. Setting the number of views alone does not necessarily reproduce the original experimental configuration.

The held-out test images remain excluded from MVS reconstruction and training at every density.

The original camera partitions are available in [`splits/RedRoom/`](splits/RedRoom/):

| Configuration | Partition |
|:---|:---|
| RedRoom-12 | [train_12.txt](splits/RedRoom/train_12.txt) |
| RedRoom-24 | [train_24.txt](splits/RedRoom/train_24.txt) |
| RedRoom-36 | [train_36.txt](splits/RedRoom/train_36.txt) |
| RedRoom-58 | [train_58.txt](splits/RedRoom/train_58.txt) |
| Fixed test views | [test_fixed.txt](splits/RedRoom/test_fixed.txt) |

The measurements are available in [sparse-view results](results/sparse_views/) and [indoor results](results/indoor/) (58 views).

## DTU Evaluation

The DTU experiments use the 7,000-iteration PosDoF pipeline.

The prepared DTU configuration contains three reconstruction views per scan and does not contain an independent held-out novel-view test set.

Accordingly, DTU image-quality measurements correspond to reconstruction/input-view quality and should not be interpreted as held-out novel-view results.

| Evaluation property | DTU configuration |
|:---|:---|
| Reconstruction views | 3 per scan |
| Training iterations | 7,000 |
| Independent held-out test views | Not available |
| Image-quality evaluation | Reconstruction/input-view quality |

The [DTU results](results/dtu/) contain metadata for 15 SparseSurf and 15 PosDoF reconstructions.

| Method | Total Gaussian count |
|:---|---:|
| SparseSurf | 19,645,761 |
| PosDoF | 16,905,305 |
| **Aggregate reduction** | **13.95%** |

See the [CSV summary](results/dtu/summary.csv) and [JSON summary](results/dtu/summary.json). Prepared DTU scene assets remain subject to applicable redistribution conditions.

## Experimental Protocol

SparseSurf, PosDoF, and the coverage-aware variant are compared using consistent experimental configurations.

The following conditions should be preserved when reproducing the experiments:

- Original training and test camera partitions.
- Corresponding prepared scene representations.
- Scene-specific training-view counts.
- A 7,000-iteration training schedule.
- Consistent rendering configurations.
- Consistent image-quality evaluation implementations.
- Final Gaussian representations without additional post-training pruning or compression.

PosDoF does not introduce a Gaussian-count loss, an additional pruning rule, or a fixed population target.

The reported Gaussian population is obtained from the final trained representation.

For comparisons involving rendering throughput, the hardware, software environment, rendering resolution, and measurement procedure should be considered. Throughput measurements obtained on different hardware are not directly interchangeable.

## Experimental Assets

| Component | Availability |
|:---|:---|
| PosDoF implementation | [Available](code/PosDoF/) |
| Coverage-aware implementation | [Available](code/Coverage/) |
| Supporting scripts | [Available; validation pending](scripts/) |
| Configuration templates | [Available](configs/) |
| Original indoor and synthetic images | [Available](https://github.com/3dresearch26/supplementary-material/releases/tag/dataset-v1) |
| Exact RedRoom partitions | [Available](splits/RedRoom/) |
| Original quantitative measurements and representation statistics | [Available](results/) |
| Ablation metadata | [Available](results/ablations/) |
| DTU metadata | [Available](results/dtu/) |
| Prepared COLMAP/MVS scenes | Pending separate release |
| Selected pretrained Gaussian representations | Pending separate release |

Larger reconstruction assets will be distributed separately to support selective downloads by dataset, scene and method, subject to licensing. Third-party baseline implementations and trained models are not bundled separately.

## Reproducibility

The artifact supports metadata-based verification now; pretrained evaluation and full reproduction are pending the remaining assets and command validation.

### Result Verification

The original measurements and representation statistics are available in [`results/`](results/). Reviewers can inspect aggregate and per-view metrics, Gaussian counts, PLY sizes, sparse-view comparisons, positional ablation results and DTU reconstruction results without a GPU. This verifies reported statistics from stored measurements, rather than independently recomputing image-quality metrics.

### Pretrained Model Evaluation

Pretrained Gaussian representations and corresponding prepared scenes will allow independent rendering and image-quality evaluation without repeating the training process.

The original camera configurations and evaluation implementation should be retained when evaluating these representations.

### Full Experimental Reproduction

Full reproduction requires the corresponding prepared scenes, camera partitions, checkpoint and experimental configurations. The commands and supporting scripts are pending end-to-end validation.

The principal workflow is:

```text
Original training images
          |
          v
Camera registration and MVS geometry
          |
          v
Prepared scene representation
          |
          v
Gaussian initialisation
          |
          v
PosDoF positional optimisation
          |
          v
Final Gaussian representation
          |
          v
Rendering and quantitative evaluation
```

For the coverage-aware variant, coverage-driven Gaussian insertion is additionally performed during optimisation.

### Numerical Consistency

Gaussian splatting optimisation involves GPU-based numerical operations and may exhibit variations across hardware and software configurations.

Reproduction should therefore consider consistency in the experimental protocol, reconstruction quality, representation compactness, and the reported comparative trends rather than assume bitwise-identical outputs across different computing environments.

## License

The source code distributed in this repository is provided under the terms of the [MIT License](LICENSE), except where otherwise specified.

Third-party implementations, dependencies, pretrained checkpoints, and externally sourced datasets remain subject to their respective licensing and redistribution conditions.

The repository license should not be interpreted as superseding the licenses of third-party components.

## Anonymous Artifact Evaluation

This repository is maintained anonymously during the review and artifact preparation process.

Author information, institutional affiliations, and formal citation metadata will be included when de-anonymisation is permitted.

The repository will be updated with the finalized experimental assets, reproduction instructions, and corresponding version information for artifact evaluation.

---

**PosDoF — Constraining Positional Freedom for Compact 3D Gaussian Splatting from Sparse Views**

ACM Multimedia Systems Conference (MMSys 2027)
