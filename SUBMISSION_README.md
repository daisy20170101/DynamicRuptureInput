# Event Submission Scripts - Usage Guide

This directory contains scripts for submitting SLURM jobs iteratively for multiple seismic events.

## Event List

The following events will be processed:
- 20240805
- 20120901
- 20111207
- 20210101
- 20201230

## Files Created

1. **`submit_events.sh`** - Bash version of submission script
2. **`submit_events.py`** - Python version of submission script
3. **`template_parameter.par`** - Template parameter file (EXAMPLE)
4. **`template_run_simulation.slurm`** - Template SLURM job script (EXAMPLE)

## Setup Instructions

### Step 1: Create Template Directory

```bash
mkdir -p template
```

### Step 2: Prepare Template Files

Place your actual template files in the `template/` directory:

```bash
# Copy your real parameter file
cp /path/to/your/parameter.par template/

# Copy your real SLURM script
cp /path/to/your/run_simulation.slurm template/

# Copy any other input files (mesh files, etc.)
cp /path/to/your/mesh_file.msh2 template/
```

### Step 3: Customize the Scripts

**Edit the script you want to use:**

For bash version:
```bash
nano submit_events.sh
```

For Python version:
```bash
nano submit_events.py
```

**Modify these sections:**

1. **INPUT_FILES array/list** - Add all files that need to be copied
2. **SLURM_SCRIPT name** - Set your actual SLURM script filename
3. **modify_parameter_file function** - Customize how the Source term is updated

### Step 4: Customize Parameter Modification

The key part to customize is how the event date affects the parameter file.

**Example 1: Simple date replacement**
```bash
sed -i "s/event_date = .*/event_date = ${event}/" "${PARAM_FILE}"
```

**Example 2: Extract date components**
```bash
year=${event:0:4}
month=${event:4:2}
day=${event:6:2}
sed -i "s/^year.*/year ${year}/" "${PARAM_FILE}"
sed -i "s/^month.*/month ${month}/" "${PARAM_FILE}"
sed -i "s/^day.*/day ${day}/" "${PARAM_FILE}"
```

**Example 3: Multiple Source parameters**
If your parameter.par has a Source section like:
```
!Source
latitude = -41.3
longitude = 174.75
event_date = 20240805
```

You can use targeted replacements to update specific lines.

## Usage

### Using Bash Script

```bash
./submit_events.sh
```

### Using Python Script

```bash
python submit_events.py
```

or

```bash
./submit_events.py
```

## What the Scripts Do

For each event in the list, the scripts will:

1. Create a new directory: `simulations/event_YYYYMMDD/`
2. Copy all input files from `template/` to the event directory
3. Modify the `parameter.par` file to update the Source term with the event-specific information
4. Submit the SLURM job using `sbatch`
5. Report the job ID

## Directory Structure After Execution

```
DynamicRuptureInput/
├── template/                          # Your template files
│   ├── parameter.par
│   ├── run_simulation.slurm
│   └── mesh_file.msh2
├── simulations/                       # Created by script
│   ├── event_20240805/
│   │   ├── parameter.par             # Modified for this event
│   │   ├── run_simulation.slurm
│   │   ├── mesh_file.msh2
│   │   ├── simulation_12345.out      # SLURM output
│   │   └── simulation_12345.err      # SLURM errors
│   ├── event_20120901/
│   ├── event_20111207/
│   ├── event_20210101/
│   └── event_20201230/
├── submit_events.sh
└── submit_events.py
```

## Monitoring Jobs

Check job status:
```bash
squeue -u $USER
```

Check specific job details:
```bash
scontrol show job <job_id>
```

Cancel a job:
```bash
scancel <job_id>
```

Cancel all your jobs:
```bash
scancel -u $USER
```

## Troubleshooting

### Issue: "sbatch: command not found"
- You're not on a SLURM system, or SLURM is not in your PATH
- Make sure you're running this on your cluster login node

### Issue: "parameter.par not found"
- Make sure you've created the `template/` directory
- Verify your template files are in the correct location

### Issue: Jobs failing immediately
- Check the `.err` files in each event directory
- Verify your SLURM script has the correct module loads and paths
- Test running the simulation manually in one event directory first

### Issue: Wrong parameters in parameter.par
- The modification function needs to be customized for your specific parameter file format
- Add `echo` or `print` statements to debug what's being replaced
- Test the sed/regex patterns manually before running the full batch

## Customization Tips

1. **Add event-specific parameters**: You can create a dictionary/associative array mapping events to specific parameters (magnitude, location, etc.)

2. **Dry run mode**: Add a flag to test without actually submitting jobs:
   ```bash
   DRY_RUN=true ./submit_events.sh  # Just creates dirs and modifies files
   ```

3. **Job dependencies**: If events should run sequentially, use SLURM dependencies:
   ```bash
   sbatch --dependency=afterok:$PREVIOUS_JOB_ID run_simulation.slurm
   ```

4. **Email notifications**: Add to your SLURM script:
   ```bash
   #SBATCH --mail-type=END,FAIL
   #SBATCH --mail-user=your.email@domain.com
   ```

## Need Help?

Please provide:
1. An example of your actual `parameter.par` file structure
2. The specific Source term format you need to modify
3. Your SLURM script requirements

This will help customize the scripts more precisely for your use case.
