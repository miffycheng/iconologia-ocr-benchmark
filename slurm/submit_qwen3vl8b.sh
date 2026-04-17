#!/bin/bash
#SBATCH --job-name=ocr_qwen3vl8b
#SBATCH --account=carboni-ic
#SBATCH --partition=IllinoisComputes-GPU
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --gres=gpu:A100
#SBATCH --output=logs/ocr_qwen3vl8b_%j.out
#SBATCH --error=logs/ocr_qwen3vl8b_%j.err
##SBATCH --mail-user=carboni@illinois.edu
##SBATCH --mail-type=BEGIN,END

echo "========================================"
echo "  JOB  : $SLURM_JOB_ID"
echo "  MODEL: Qwen3-VL-8B-catmus (LoRA)"
echo "  NODE : $SLURMD_NODENAME"
echo "  TIME : $(date)"
echo "========================================"

module load anaconda3          # adjust to your cluster's module name
conda activate ocr_qwen3vl8b   # adjust to your conda env name

export HF_HOME=/scratch/$USER/.cache/huggingface
export TRANSFORMERS_CACHE=$HF_HOME
mkdir -p $HF_HOME logs

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python "${SCRIPT_DIR}/run_qwen3vl8b.py" \
    --image_dir    "${SCRIPT_DIR}/images" \
    --output_dir   "${SCRIPT_DIR}/results" \
    --hf_cache_dir "$HF_HOME"

echo "[INFO] Done at $(date)"
