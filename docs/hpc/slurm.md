# Slurm jobs

Start with the [submission example](quickstart.md). Check your system manual for partition, project and resource requirements. Place [SBATCH directives](https://slurm.schedmd.com/sbatch.html) before the first executable line. Shell variables inside directives are literal.

| Operation | Command |
| --- | --- |
| View partitions | `sinfo` |
| Submit | `sbatch -A PROJECT -p PARTITION job.sh` |
| Inspect a queued job | `squeue -j JOB_ID -o "%.18i %.10T %.25R"` |
| Review finished steps | `sacct -j JOB_ID --format=JobID,State,Elapsed,MaxRSS,ExitCode` |
| Cancel your job | `scancel JOB_ID` |

## Size the allocation

`-N` requests nodes, `-n` tasks, `-c` CPUs per task and `-t` a time limit. Specify memory and GPUs using the site's accepted options. For threaded workloads set `OMP_NUM_THREADS` to match the CPUs assigned per task. Check step-level memory if the summary row is empty.

## Array jobs

For ten independent runs, `#SBATCH --array=0-9%2` permits up to two active elements at a time. Use `"$SLURM_ARRAY_TASK_ID"` to select an input and `#SBATCH --output=run-%A_%a.log` for separate logs. Confirm site limits before a large sweep.

## Troubleshooting

A pending reason of `Priority` or `Resources` can be normal. For an invalid account or partition, check your project's allocation. For timeouts or out-of-memory failures, inspect the log and accounting information before increasing the request. Avoid frequent polling of shared scheduler services.
