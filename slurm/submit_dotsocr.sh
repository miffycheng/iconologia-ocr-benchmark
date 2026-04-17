#!/bin/bash
#SBATCH --job-name=ocr_dotsocr
#SBATCH --account=carboni-ic
#SBATCH --partition=IllinoisComputes-GPU
#SBATCH --time=12:00:00
#SBATCH --nodes=1
#SBATCH --ntasks-per-node=32
#SBATCH --gres=gpu:A100
#SBATCH --output=logs/ocr_dotsocr_%j.out
#SBATCH --error=logs/ocr_dotsocr_%j.err
##SBATCH --mail-user=carboni@illinois.edu
##SBATCH --mail-type=BEGIN,END

echo "========================================"
echo "  JOB  : $SLURM_JOB_ID"
echo "  MODEL: dots.ocr"
echo "  NODE : $SLURMD_NODENAME"
echo "  TIME : $(date)"
echo "========================================"

module load anaconda3       # adjust to your cluster's module name
conda activate dots_ocr     # must match the env created during setup

# dots.ocr needs its repo on PYTHONPATH to import dots_ocr.utils
DOTS_REPO="${HOME}/dots.ocr"   # ← adjust to where you cloned the repo
export PYTHONPATH="${DOTS_REPO}:${PYTHONPATH}"

mkdir -p logs

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"

python "${SCRIPT_DIR}/run_dotsocr.py" \
    --image_dir   "${SCRIPT_DIR}/images" \
    --output_dir  "${SCRIPT_DIR}/results" \
    --weights_dir "${DOTS_REPO}/weights/DotsOCR"

echo "[INFO] Done at $(date)"
