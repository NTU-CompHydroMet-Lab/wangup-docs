# Run a first Slurm job

Get your system username, login node, account and partition from [your allocation](iservice.md). Replace uppercase placeholders. From your laptop, connect with `ssh HPC_USER@LOGIN_HOST`. On the login node, inspect the available partitions with `sinfo` where permitted.

## Submit a small job

Save as `check.sh` in a writable directory shared with compute nodes. Use a partition that permits a single CPU task. If the site requires a full node or GPU allocation, follow its example resource request.

```bash
#!/bin/bash
#SBATCH --job-name=wangup-check
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=00:05:00
#SBATCH --output=check-%j.log
set -eu
srun hostname
srun uname -m
srun pwd
```

```bash
sbatch -A PROJECT -p PARTITION check.sh
squeue -u "$USER"
```

Record the returned job ID. Check `check-JOB_ID.log` and, where accounting is enabled, `sacct -j JOB_ID --format=JobID,State,ExitCode,Elapsed`. Expect the allocated hostname, target CPU architecture, working directory and a zero exit code.

## Interactive test

Use the site's `salloc` example for a short allocation. Once granted, run `srun --pty bash` if supported. Verify `hostname` before testing your application. For a GPU allocation check `nvidia-smi` inside the step. Exit the step and release the allocation when finished.

Next, [transfer inputs](transfer.md), [test the container](containers.md) and adjust [job resources](slurm.md).
