#!/bin/bash
#SBATCH --job-name=ocr_firered
#SBATCH --account=carboni-ic
#SBATCH --partition=IllinoisComputes-GPU
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --gres=gpu:A100
#SBATCH --output=logs/ocr_firered_%j.out
#SBATCH --error=logs/ocr_firered_%j.err
##SBATCH --mail-user=carboni@illinois.edu
##SBATCH --mail-type=BEGIN,END

echo "========================================"
echo "  JOB  : $SLURM_JOB_ID"
echo "  MODEL: FireRed-OCR"
echo "  NODE : $SLURMD_NODENAME"
echo "  TIME : $(date)"
echo "========================================"

module load anaconda3          # adjust to your cluster's module name
conda activate ocr_firered     # adjust to your conda env name

export HF_HOME=/scratch/$USER/.cache/huggingface
export TRANSFORMERS_CACHE=$HF_HOME
mkdir -p $HF_HOME logs

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
FIRERED_REPO="${HOME}/FireRed-OCR"   # ← adjust to where you cloned the repo

python "${SCRIPT_DIR}/run_firered.py" \
    --image_dir    "${SCRIPT_DIR}/images" \
    --output_dir   "${SCRIPT_DIR}/results" \
    --repo_dir     "${FIRERED_REPO}" \
    --hf_cache_dir "$HF_HOME"

echo "[INFO] Done at $(date)"
