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
    "parameter.par"
    "mesh_file.msh2"
    # Add other input files here
)

# SLURM job script name (modify as needed)
SLURM_SCRIPT="run_simulation.slurm"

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

    # Modify parameter.par file - Update Source term
    PARAM_FILE="${EVENT_DIR}/parameter.par"

    if [ -f "${PARAM_FILE}" ]; then
        # Example: Replace event date in Source section
        # Modify this sed command based on your actual parameter.par structure

        # Option 1: Replace a line containing "event_date"
        sed -i "s/event_date = .*/event_date = ${event}/" "${PARAM_FILE}"

        # Option 2: Replace a specific Source parameter
        # sed -i "s/^SourceDate.*/SourceDate ${event}/" "${PARAM_FILE}"

        # Option 3: More complex replacement (example)
        # Extract year, month, day from event string
        # year=${event:0:4}
        # month=${event:4:2}
        # day=${event:6:2}
        # sed -i "s/^year.*/year ${year}/" "${PARAM_FILE}"
        # sed -i "s/^month.*/month ${month}/" "${PARAM_FILE}"
        # sed -i "s/^day.*/day ${day}/" "${PARAM_FILE}"

        echo "  Modified parameter.par for event ${event}"
    else
        echo "  ERROR: parameter.par not found in ${EVENT_DIR}"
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
