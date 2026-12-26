# Compute environment

[Connect through the jump host](access.md#ssh) with the same lab account on all four machines. **Your NAS files are shared across hosts. Your home directory, containers and running jobs are local to each host.**

## Where your files live

| Path | Use | Available on |
| --- | --- | --- |
| `/home/NAS/house/$USER-$(id -u)` | Personal projects, checkpoints and results | All four hosts |
| `/home/NAS/data` | Shared datasets, read-only | All four hosts |
| `$HOME` | Environments, caches and scratch files | This host only |

To resume a running [tmux session](../tools.md#sessions) on `up3080`, reconnect to 3080. On another host, open the same [NAS project](../storage/overview.md#managing-files) and [start its container](development.md#containers) there.

## GPUs

| Host | GPU | VRAM |
| --- | --- | --- |
| `up3080` | RTX 3080 | 10 GB |
| `up3090` | RTX 3090 Ti | 24 GB |
| `up4090` | RTX 4090 | 24 GB |
| `ripper` | CPU only | — |

Check current GPU use with `nvidia-smi`. Coordinate [long jobs](../rules-of-conduct.md) in [Discord · 哈啦區](https://discord.com/channels/1085232801722421258/1154264028823166976). See [CPU and RAM by host](../../infrastructures/computing-specs.md#compute-servers).
