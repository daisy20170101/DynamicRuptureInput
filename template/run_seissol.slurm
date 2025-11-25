#!/bin/bash

#SBATCH -J visco
#SBATCH --time=5:30:00
#SBATCH --mem-per-cpu=4G
#SBATCH --ntasks=12
#SBATCH --nodes=3
#SBATCH --ntasks-per-node=4
#SBATCH --cpus-per-task=2

# User specific aliases and functions
module purge
module load slurm
module load shared prefix/2024
module load SeisSol/1.1.4-foss-2023a-Python-3.11.3

srun --mpi=pmix  /home/DuoL/seissol_bin/bin/SeisSol_Release_dskx_3_viscoelastic2 parameters.par
