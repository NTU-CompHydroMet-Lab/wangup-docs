# Cluster architecture

A login node handles editing and submission. A transfer endpoint moves files. A compute node runs work assigned by the scheduler. Shared storage connects these roles. Verify the job's working directory and mounts on a compute node before scaling up.

## Translate a workload into a request

| Workload | Starting point | Check |
| --- | --- | --- |
| One Python process with eight CPU threads | One task, eight CPUs per task | Set thread pools to the allocated size |
| Independent parameter sweeps | One array element per input | Give each element distinct logs and output paths |
| MPI | Multiple tasks launched with the site-supported MPI integration | Match the MPI library and network fabric |
| Multi-GPU training | Request GPU devices and launch workers using the framework's supported launcher | Verify one worker per intended device and the effective batch size |

A resource allocation sets limits. Your application or launcher must use the assigned resources. Measure throughput, peak memory and output size on a representative sample before increasing node count. See [Slurm](slurm.md).
