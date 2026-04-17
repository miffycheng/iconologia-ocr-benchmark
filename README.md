# Historical OCR Benchmark — Iconologia Corpus

Evaluating OCR models on early modern printed historical documents from the *Iconologia* corpus, across multiple languages and page layout types.

---

## Project Structure

```
exp/
├── images/                  # Input images (18 pages)
├── PDF/                     # TEI-XML ground truth files (one per book)
├── results/                 # OCR output JSON files (one per model)
├── scripts/                 # Inference scripts for each model
│   ├── run_qwen35.py
│   ├── run_qwen3vl8b.py
│   ├── run_firered.py
│   └── run_dotsocr.py
├── slurm/                   # SLURM job scripts for Campus Cluster
│   ├── submit_qwen35.sh
│   ├── submit_qwen3vl8b.sh
│   ├── submit_firered.sh
│   └── submit_dotsocr.sh
├── analysis/                # Analysis scripts
│   ├── extract_gt.py        # Extract ground truth from TEI-XML
│   └── analyze_ocr.ipynb    # Results analysis notebook
├── metadata.json            # Image metadata (language + layout labels)
├── results_with_gt.json     # Combined OCR outputs + ground truth
└── results_cleaned.csv      # Cleaned results with length ratios
```

---

## Dataset

18 pages selected from 11 books in the Iconologia corpus, covering:

| Language | Pages |
|---|---|
| Italian (it) | 6 |
| Dutch (nl) | 4 |
| English (en) | 3 |
| French (fr) | 1 |
| German (de) | 1 |
| Latin (la) | 1 |

| Layout | Pages |
|---|---|
| image_with_caption | 6 |
| mixed_complex | 6 |
| text_heavy_structured | 4 |
| single_column | 2 |

---

## Models

| Model | Description | max_new_tokens |
|---|---|---|
| Qwen/Qwen3.5-9B | General-purpose language model (baseline) | 4096 |
| small-models-for-glam/Qwen3-VL-8B-catmus | LoRA fine-tune on medieval Latin manuscripts | 4096 |
| FireRedTeam/FireRed-OCR | Document-specialized OCR model | 8192 |
| rednote-hilab/dots.ocr | Document-specialized OCR model | — |

---

## Setup

### Requirements

- UIUC Campus Cluster account with IllinoisComputes-GPU allocation
- HuggingFace account (for gated models)

### Environment Setup

Each model requires its own conda environment.

**Qwen3.5**
```bash
conda create -n ocr_qwen35 python=3.11 -y
conda activate ocr_qwen35
pip install "transformers>=4.51.0" torchvision pillow accelerate
```

**GLAM (Qwen3-VL-8B-catmus)**
```bash
conda create -n ocr_qwen3vl8b python=3.11 -y
conda activate ocr_qwen3vl8b
pip install "transformers>=4.57.1" peft pillow accelerate torchvision
```

**FireRed-OCR**
```bash
conda create -n ocr_firered python=3.11 -y
conda activate ocr_firered
pip install transformers qwen-vl-utils accelerate torchvision
git clone https://github.com/FireRedTeam/FireRed-OCR.git
```

**Dots OCR**
```bash
conda create -n dots_ocr python=3.12 -y
conda activate dots_ocr
git clone https://github.com/rednote-hilab/dots.ocr.git
cd dots.ocr
pip install torch==2.7.0 torchvision==0.22.0 torchaudio==2.7.0 --index-url https://download.pytorch.org/whl/cu128
pip install -e .
python3 tools/download_model.py
```

### HuggingFace Login

Required for downloading gated models. Run on the login node before submitting jobs:

```bash
python -c "from huggingface_hub import login; login(token='your_token')"
```

---

## Running Experiments

### On UIUC Campus Cluster

> Note: All model weights must be pre-downloaded on the login node. Compute nodes have no internet access.

Submit jobs via SLURM:

```bash
cd ~/exp
sbatch slurm/submit_qwen35.sh
sbatch slurm/submit_qwen3vl8b.sh
sbatch slurm/submit_firered.sh
sbatch slurm/submit_dotsocr.sh
```

Check job status:
```bash
squeue -u your_netid
```

Results will be saved to `results/`.

---

## Analysis

### 1. Extract ground truth from TEI-XML

```bash
python analysis/extract_gt.py
```

Output: `results_with_gt.json`

### 2. Run analysis notebook

Open `analysis/analyze_ocr.ipynb` and run all cells.

Output: `results_cleaned.csv`


---

## Authors

Miffy Cheng — University of Illinois Urbana-Champaign
