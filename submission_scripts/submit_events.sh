#!/bin/bash
#
# Script to submit SLURM jobs for multiple seismic events
# Author: Auto-generated for DynamicRuptureInput
# Usage: ./submit_events.sh

# Configuration
BASE_DIR=$(pwd)
TEMPLATE_DIR="${BASE_DIR}/template"  # Directory with template files
OUTPUT_BASE_DIR="${BASE_DIR}/simulations"  # Base directory for simulation runs

# Event list
events=("20240805" "20120901" "20111207" "20210101" "20201230")

# Input files to copy (modify as needed)
INPUT_FILES=(
    "parameters.par"
    "run_seissol.slurm"
    "welbasin_mat3d_rot_visco.yaml"
    "siteModel2_mesh_1.txt"
    # Add mesh directory, source directories, etc. as needed
    # You may need to copy: mesh/, source4/, etc.
)

# SLURM job script name
SLURM_SCRIPT="run_seissol.slurm"

# Create output base directory if it doesn't exist
mkdir -p "${OUTPUT_BASE_DIR}"

echo "Starting batch submission for ${#events[@]} events..."
echo "=========================================="

# Loop through each event
for event in "${events[@]}"; do
    echo ""
    echo "Processing event: ${event}"

    # Create event-specific directory
    EVENT_DIR="${OUTPUT_BASE_DIR}/event_${event}"
    mkdir -p "${EVENT_DIR}"
    echo "  Created directory: ${EVENT_DIR}"

    # Copy input files
    for file in "${INPUT_FILES[@]}"; do
        if [ -f "${TEMPLATE_DIR}/${file}" ]; then
            cp "${TEMPLATE_DIR}/${file}" "${EVENT_DIR}/"
            echo "  Copied: ${file}"
        else
            echo "  WARNING: ${file} not found in ${TEMPLATE_DIR}"
        fi
    done

    # Modify parameters.par file - Update Source term and Output path
    PARAM_FILE="${EVENT_DIR}/parameters.par"

    if [ -f "${PARAM_FILE}" ]; then
        # Update FileName in SourceType section: source4/YYYYMMDD_up.nrf
        sed -i "s|FileName = 'source4/[0-9]*_up\.nrf'|FileName = 'source4/${event}_up.nrf'|" "${PARAM_FILE}"

        # Update OutputFile: mYYYYMMDD/stf1vis
        sed -i "s|OutputFile = 'm[0-9]*/stf1vis'|OutputFile = 'm${event}/stf1vis'|" "${PARAM_FILE}"

        # Also update the job name in SLURM script to include event
        SLURM_FILE="${EVENT_DIR}/${SLURM_SCRIPT}"
        if [ -f "${SLURM_FILE}" ]; then
            sed -i "s/#SBATCH -J visco/#SBATCH -J visco_${event}/" "${SLURM_FILE}"
        fi

        echo "  Modified parameters.par for event ${event}"
        echo "    - Source: source4/${event}_up.nrf"
        echo "    - Output: m${event}/stf1vis"
    else
        echo "  ERROR: parameters.par not found in ${EVENT_DIR}"
        continue
    fi

    # Submit SLURM job
    if [ -f "${EVENT_DIR}/${SLURM_SCRIPT}" ]; then
        cd "${EVENT_DIR}"
        JOB_ID=$(sbatch "${SLURM_SCRIPT}" | awk '{print $4}')
        echo "  Submitted SLURM job: ${JOB_ID}"
        cd "${BASE_DIR}"
    else
        echo "  WARNING: ${SLURM_SCRIPT} not found in ${EVENT_DIR}"
        echo "  You may need to copy or create the SLURM script"
    fi

    echo "  Completed setup for event ${event}"
    echo "  ----------------------------------------"
done

echo ""
echo "=========================================="
echo "All submissions completed!"
echo "Check job status with: squeue -u \$USER"
