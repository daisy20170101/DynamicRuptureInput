# SeisSol Event Submission Guide

## Quick Start

### 1. Prepare Your Template Directory

The scripts expect a `template/` directory with your base configuration files:

```bash
mkdir -p template
```

Copy your files into the template directory:
```bash
# From your working directory, copy the necessary files:
cp parameters.par template/
cp run_seissol.slurm template/
cp welbasin_mat3d_rot_visco.yaml template/
cp siteModel2_mesh_1.txt template/

# If you need mesh and source directories, you can either:
# Option 1: Copy them to template/ (if they're small)
cp -r mesh/ template/
cp -r source4/ template/

# Option 2: Create symlinks in each event directory (recommended for large files)
# The script will need to be modified to create symlinks instead of copying
```

### 2. Verify Your Source Files Exist

Make sure you have all 5 source files ready:
- `source4/20240805_up.nrf`
- `source4/20120901_up.nrf`
- `source4/20111207_up.nrf`
- `source4/20210101_up.nrf`
- `source4/20201230_up.nrf`

### 3. Run the Submission Script

**Using Bash:**
```bash
./submit_events.sh
```

**Using Python:**
```bash
python submit_events.py
```

## What the Scripts Do

For each event (20240805, 20120901, 20111207, 20210101, 20201230):

1. **Create directory:** `simulations/event_YYYYMMDD/`

2. **Copy files:**
   - `parameters.par`
   - `run_seissol.slurm`
   - `welbasin_mat3d_rot_visco.yaml`
   - `siteModel2_mesh_1.txt`

3. **Modify parameters.par:**
   - Update: `FileName = 'source4/YYYYMMDD_up.nrf'`
   - Update: `OutputFile = 'mYYYYMMDD/stf1vis'`

4. **Modify SLURM script:**
   - Update job name: `#SBATCH -J visco_YYYYMMDD`

5. **Submit job:** Run `sbatch run_seissol.slurm`

## Directory Structure After Running

```
DynamicRuptureInput/
├── template/
│   ├── parameters.par
│   ├── run_seissol.slurm
│   ├── welbasin_mat3d_rot_visco.yaml
│   ├── siteModel2_mesh_1.txt
│   ├── mesh/                      (optional - or use symlinks)
│   └── source4/                   (optional - or use symlinks)
│
├── simulations/
│   ├── event_20240805/
│   │   ├── parameters.par         (modified: source4/20240805_up.nrf)
│   │   ├── run_seissol.slurm      (modified: job name)
│   │   ├── welbasin_mat3d_rot_visco.yaml
│   │   ├── siteModel2_mesh_1.txt
│   │   ├── slurm-12345.out        (SLURM output)
│   │   └── m20240805/             (SeisSol output directory)
│   │
│   ├── event_20120901/
│   ├── event_20111207/
│   ├── event_20210101/
│   └── event_20201230/
│
├── submit_events.sh
├── submit_events.py
└── SEISSOL_SUBMISSION_GUIDE.md
```

## Important Notes

### Large File Handling (mesh, source directories)

If your `mesh/` or `source4/` directories are large, **don't copy them**. Instead, use symlinks:

**Modify the scripts to add symlinks after file copying:**

In bash script, add after the file copying loop:
```bash
# Create symlinks to shared directories
ln -s "$(pwd)/mesh" "${EVENT_DIR}/mesh"
ln -s "$(pwd)/source4" "${EVENT_DIR}/source4"
```

In Python script, add after `copy_input_files(event_dir)`:
```python
# Create symlinks to shared directories
import os
os.symlink(BASE_DIR / "mesh", event_dir / "mesh")
os.symlink(BASE_DIR / "source4", event_dir / "source4")
```

### Output Directories

SeisSol will create output directories like `m20240805/` automatically. Make sure you have write permissions in the simulation directories.

### Monitoring Jobs

```bash
# Check all your jobs
squeue -u $USER

# Check specific job
scontrol show job <job_id>

# View output in real-time
tail -f simulations/event_20240805/slurm-*.out

# Cancel a job
scancel <job_id>

# Cancel all your jobs
scancel -u $USER
```

### Checking Results

After jobs complete:
```bash
# Check if output was created
ls simulations/event_20240805/m20240805/

# Check SLURM logs for errors
less simulations/event_20240805/slurm-*.err
```

## Customization

### Adding More Input Files

Edit the `INPUT_FILES` array/list in the script:

**Bash:**
```bash
INPUT_FILES=(
    "parameters.par"
    "run_seissol.slurm"
    "welbasin_mat3d_rot_visco.yaml"
    "siteModel2_mesh_1.txt"
    "your_additional_file.txt"
)
```

**Python:**
```python
INPUT_FILES = [
    "parameters.par",
    "run_seissol.slurm",
    "welbasin_mat3d_rot_visco.yaml",
    "siteModel2_mesh_1.txt",
    "your_additional_file.txt",
]
```

### Changing Event List

Edit the event list at the top of the script:

**Bash:**
```bash
events=("20240805" "20120901" "20111207" "20210101" "20201230")
```

**Python:**
```python
EVENT_LIST = ['20240805', '20120901', '20111207', '20210101', '20201230']
```

### Modifying SLURM Resources

Edit `template/run_seissol.slurm` to change:
- Time limit: `#SBATCH --time=5:30:00`
- Memory: `#SBATCH --mem-per-cpu=4G`
- Nodes/tasks: `#SBATCH --ntasks=12`, `#SBATCH --nodes=3`

## Troubleshooting

### Problem: Files not found in template/
**Solution:** Make sure all files are in the `template/` directory, or use symlinks.

### Problem: Source files not found
**Solution:**
- Either copy `source4/` to `template/source4/`
- Or create symlinks in each event directory
- Or place `source4/` at the same level as `simulations/`

### Problem: Mesh file not found
**Solution:** Same as source files - either copy or symlink the `mesh/` directory.

### Problem: Jobs fail immediately
**Solution:**
- Check SLURM error files: `simulations/event_*/slurm-*.err`
- Verify module loads work on your cluster
- Check SeisSol executable path: `/home/DuoL/seissol_bin/bin/SeisSol_Release_dskx_3_viscoelastic2`
- Run one simulation manually first to test

### Problem: Wrong parameters in parameters.par
**Solution:** Check the modified file manually:
```bash
grep "FileName" simulations/event_20240805/parameters.par
grep "OutputFile" simulations/event_20240805/parameters.par
```

## Testing Before Full Batch Submission

Test with one event first:

**Bash:**
```bash
# Modify the script temporarily
events=("20240805")  # Just one event
./submit_events.sh
```

**Python:**
```python
# Modify the script temporarily
EVENT_LIST = ['20240805']  # Just one event
python submit_events.py
```

Then check if it works before running all 5 events.

## Need Help?

Check:
1. Are your source files named correctly? `source4/YYYYMMDD_up.nrf`
2. Does your template directory have all necessary files?
3. Do the SLURM modules load correctly on your cluster?
4. Is the SeisSol executable path correct?

Contact your cluster administrator if you have issues with SLURM or module loading.
