# Compute environment

[Connect through the jump host](access.md#ssh) with the same lab account on all four machines. **Your NAS files are shared across hosts. Your home directory, containers and running jobs are local to each host.**

## Where your files live

| Path | Use | Available on |
| --- | --- | --- |
| `/home/NAS/house/$USER` | Personal projects, checkpoints and results | All four hosts |
| `/home/NAS/data` | Shared datasets, read-only | All four hosts |
| `$HOME` | Environments, caches and scratch files | This host only |

To move work from `up3080` to `up4090`, open the same [NAS project](../storage/overview.md#managing-files) and [start its container](development.md#containers) on 4090. To resume a running [tmux session](../tools.md#sessions), reconnect to 3080.

## GPUs

| Host | GPU | VRAM |
| --- | --- | --- |
| `up3080` | RTX 3080 Ti | 12 GB |
| `up3090` | RTX 3090 | 24 GB |
| `up4090` | RTX 4090 | 24 GB |
| `ripper` | CPU only | — |

Check current GPU use with `nvidia-smi`. [Coordinate long jobs](../rules-of-conduct.md) in the lab channel. See [CPU and RAM by host](../../infrastructures/computing-specs.md#compute-servers).
