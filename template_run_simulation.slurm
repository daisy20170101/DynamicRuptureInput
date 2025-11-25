#!/bin/bash
#SBATCH --job-name=seismic_sim
#SBATCH --output=simulation_%j.out
#SBATCH --error=simulation_%j.err
#SBATCH --time=24:00:00
#SBATCH --ntasks=16
#SBATCH --mem=32G
#SBATCH --partition=compute

# SLURM job script template for seismic simulation
# Modify according to your cluster requirements and simulation code

# Load required modules (modify as needed)
module purge
module load gcc/11.2.0
module load openmpi/4.1.1
# module load your_simulation_software

# Set up environment
export OMP_NUM_THREADS=1

# Print job information
echo "Job started at: $(date)"
echo "Running on host: $(hostname)"
echo "Job ID: $SLURM_JOB_ID"
echo "Working directory: $(pwd)"
echo "Number of tasks: $SLURM_NTASKS"

# Run the simulation (modify command for your actual executable)
# Example for a typical MPI-based seismic code:
# mpirun -np $SLURM_NTASKS ./seismic_solver parameter.par

# Example for a serial code:
# ./your_simulation_code parameter.par

# Placeholder - replace with your actual simulation command
echo "Running simulation with parameter file: parameter.par"
# mpirun -np $SLURM_NTASKS your_solver parameter.par

echo "Job finished at: $(date)"
