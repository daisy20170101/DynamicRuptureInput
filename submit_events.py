#!/usr/bin/env python3
"""
Script to submit SLURM jobs for multiple seismic events
Author: Auto-generated for DynamicRuptureInput
Usage: python submit_events.py
"""

import os
import shutil
import subprocess
from pathlib import Path
import re

# Configuration
BASE_DIR = Path.cwd()
TEMPLATE_DIR = BASE_DIR / "template"  # Directory with template files
OUTPUT_BASE_DIR = BASE_DIR / "simulations"  # Base directory for simulation runs

# Event list
EVENT_LIST = ['20240805', '20120901', '20111207', '20210101', '20201230']

# Input files to copy (modify as needed)
INPUT_FILES = [
    "parameter.par",
    "mesh_file.msh2",
    # Add other input files here
]

# SLURM job script name
SLURM_SCRIPT = "run_simulation.slurm"


def create_event_directory(event_id):
    """Create directory for a specific event"""
    event_dir = OUTPUT_BASE_DIR / f"event_{event_id}"
    event_dir.mkdir(parents=True, exist_ok=True)
    return event_dir


def copy_input_files(event_dir):
    """Copy input files to event directory"""
    copied_files = []
    for filename in INPUT_FILES:
        src = TEMPLATE_DIR / filename
        dst = event_dir / filename

        if src.exists():
            shutil.copy2(src, dst)
            copied_files.append(filename)
            print(f"  Copied: {filename}")
        else:
            print(f"  WARNING: {filename} not found in {TEMPLATE_DIR}")

    return copied_files


def modify_parameter_file(param_file, event_id):
    """
    Modify the parameter.par file to update Source term for the event

    Customize this function based on your parameter.par structure
    """
    if not param_file.exists():
        print(f"  ERROR: {param_file} not found")
        return False

    # Read the file
    with open(param_file, 'r') as f:
        content = f.read()

    # Example modifications - CUSTOMIZE THESE based on your actual parameter.par format

    # Option 1: Simple replacement of event_date line
    content = re.sub(r'event_date\s*=\s*\d+', f'event_date = {event_id}', content)

    # Option 2: Extract date components
    year = event_id[:4]
    month = event_id[4:6]
    day = event_id[6:8]

    # Replace year, month, day in Source section (example)
    # content = re.sub(r'(^|\n)year\s+\d+', f'\\1year {year}', content)
    # content = re.sub(r'(^|\n)month\s+\d+', f'\\1month {month}', content)
    # content = re.sub(r'(^|\n)day\s+\d+', f'\\1day {day}', content)

    # Option 3: Replace specific Source parameters (example)
    # content = re.sub(
    #     r'!Source\s+type.*\n.*',
    #     f'!Source type\nSourceDate {year}-{month}-{day}',
    #     content
    # )

    # Write back
    with open(param_file, 'w') as f:
        f.write(content)

    print(f"  Modified parameter.par for event {event_id}")
    return True


def submit_slurm_job(event_dir, event_id):
    """Submit SLURM job for the event"""
    slurm_script = event_dir / SLURM_SCRIPT

    if not slurm_script.exists():
        print(f"  WARNING: {SLURM_SCRIPT} not found in {event_dir}")
        return None

    try:
        # Change to event directory and submit job
        result = subprocess.run(
            ['sbatch', str(slurm_script)],
            cwd=str(event_dir),
            capture_output=True,
            text=True,
            check=True
        )

        # Extract job ID from output (typically "Submitted batch job 12345")
        job_id = result.stdout.strip().split()[-1]
        print(f"  Submitted SLURM job: {job_id}")
        return job_id

    except subprocess.CalledProcessError as e:
        print(f"  ERROR submitting job: {e}")
        print(f"  STDERR: {e.stderr}")
        return None
    except FileNotFoundError:
        print("  ERROR: sbatch command not found. Are you on a SLURM system?")
        return None


def main():
    """Main execution function"""
    print(f"Starting batch submission for {len(EVENT_LIST)} events...")
    print("=" * 50)

    # Create output base directory
    OUTPUT_BASE_DIR.mkdir(parents=True, exist_ok=True)

    submitted_jobs = {}

    # Process each event
    for event_id in EVENT_LIST:
        print(f"\nProcessing event: {event_id}")

        # Create event directory
        event_dir = create_event_directory(event_id)
        print(f"  Created directory: {event_dir}")

        # Copy input files
        copy_input_files(event_dir)

        # Modify parameter file
        param_file = event_dir / "parameter.par"
        if not modify_parameter_file(param_file, event_id):
            print(f"  Skipping job submission for {event_id}")
            continue

        # Submit SLURM job
        job_id = submit_slurm_job(event_dir, event_id)
        if job_id:
            submitted_jobs[event_id] = job_id

        print(f"  Completed setup for event {event_id}")
        print("  " + "-" * 40)

    # Summary
    print("\n" + "=" * 50)
    print("All submissions completed!")
    print(f"\nSubmitted {len(submitted_jobs)} jobs:")
    for event_id, job_id in submitted_jobs.items():
        print(f"  Event {event_id}: Job {job_id}")

    print("\nCheck job status with: squeue -u $USER")


if __name__ == "__main__":
    main()
