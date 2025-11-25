# SeisSol Batch Submission Scripts

This directory contains scripts for automated batch submission of SeisSol simulations across multiple seismic events.

## Files

- **`submit_events.sh`** - Bash version of the submission script
- **`submit_events.py`** - Python version of the submission script
- **`SEISSOL_SUBMISSION_GUIDE.md`** - Detailed guide for SeisSol-specific usage
- **`SUBMISSION_README.md`** - General submission script documentation
- **`template_*.par/slurm`** - Old template examples (for reference)

## Quick Start

### 1. Setup Template Directory

From the **parent directory** (DynamicRuptureInput/):

```bash
cd ..
mkdir -p template
cp /path/to/your/parameters.par template/
cp /path/to/your/run_seissol.slurm template/
cp /path/to/your/welbasin_mat3d_rot_visco.yaml template/
cp /path/to/your/siteModel2_mesh_1.txt template/
```

### 2. Run the Script

From **this directory** (submission_scripts/):

```bash
# Using bash
./submit_events.sh

# Or using Python
python submit_events.py
```

Or from the **parent directory**:

```bash
./submission_scripts/submit_events.sh
# or
python submission_scripts/submit_events.py
```

## Events Configured

The scripts will process these 5 events:
- 20240805
- 20120901
- 20111207
- 20210101
- 20201230

## What Gets Modified

For each event, the scripts automatically update:

1. **Source file path** in parameters.par:
   ```
   FileName = 'source4/YYYYMMDD_up.nrf'
   ```

2. **Output directory** in parameters.par:
   ```
   OutputFile = 'mYYYYMMDD/stf1vis'
   ```

3. **SLURM job name**:
   ```
   #SBATCH -J visco_YYYYMMDD
   ```

## Output Structure

```
DynamicRuptureInput/
├── submission_scripts/           (this directory)
│   ├── submit_events.sh
│   ├── submit_events.py
│   └── README.md
│
├── template/                     (you create this)
│   ├── parameters.par
│   ├── run_seissol.slurm
│   └── ...
│
└── simulations/                  (created by scripts)
    ├── event_20240805/
    │   ├── parameters.par        (modified)
    │   ├── run_seissol.slurm     (modified)
    │   └── m20240805/            (SeisSol output)
    ├── event_20120901/
    └── ...
```

## Important Notes

⚠️ **Before running:**
1. Make sure `../template/` directory exists with your base files
2. Verify all source files exist: `source4/YYYYMMDD_up.nrf`
3. Test with one event first

📖 **For detailed instructions**, see `SEISSOL_SUBMISSION_GUIDE.md`

## Monitoring Jobs

```bash
# Check job status
squeue -u $USER

# View output
tail -f ../simulations/event_20240805/slurm-*.out

# Cancel all jobs
scancel -u $USER
```

## Customization

Edit the scripts to:
- Add/remove events from the list
- Change input files to copy
- Modify parameter replacement patterns
- Adjust SLURM settings

See the guides for detailed customization options.
