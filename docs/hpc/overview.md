# HPC at NCHC

Use a lab host to develop and validate a small case. For scheduled runs, choose the system covered by your project, test on one allocated node and scale after measuring memory, runtime and I/O.

| Target | Check before submitting |
| --- | --- |
| [Nano4](nano4/overview.md) | GPU type and CPU architecture for H200 or GB200 |
| [Nano5](nano5/overview.md) | GPU partition, project limit and storage policy |
| [Forerunner 1](f1/overview.md) | Processor architecture, compiler and MPI stack |
| [Taiwania 3](twnia3/overview.md) | CPU partition and thread layout |
| [TWCC](twcc/overview.md) | Service type, project billing and storage lifetime |

Start with [account access](iservice.md) and a [first Slurm job](quickstart.md). Keep compute off login nodes. Use [transfer endpoints](transfer.md) for large datasets. Record the active account, queue, code revision, environment, job ID and output location for each run.
