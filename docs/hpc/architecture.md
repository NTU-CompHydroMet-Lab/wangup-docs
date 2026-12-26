# Cluster architecture

Submit from the login node, [transfer data](transfer.md) through the designated endpoint and run workloads on allocated compute nodes.

## Translate a workload into a request

| Workload | Starting point | Check |
| --- | --- | --- |
| One Python process with eight CPU threads | One task, eight CPUs per task | Set thread pools to the allocated size |
| Independent parameter sweeps | One array element per input | Give each element distinct logs and output paths |
| MPI | Multiple tasks launched with the site-supported MPI integration | Match the MPI library and network fabric |
| Multi-GPU training | Request GPU devices and launch workers using the framework's supported launcher | Verify one worker per intended device and the effective batch size |

Check [Slurm accounting](slurm.md) for actual memory and runtime before requesting more nodes.
