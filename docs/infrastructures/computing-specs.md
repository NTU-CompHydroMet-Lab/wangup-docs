# Compute and storage specifications

## Compute servers

| Host | CPU | GPU and VRAM | Usable RAM |
| --- | --- | --- | --- |
| `up3080` | Intel i7-11700 | RTX 3080, 10 GB | 121 GiB |
| `up3090` | AMD Ryzen 9 5950X | RTX 3090 Ti, 24 GB | 76 GiB |
| `up4090` | Intel i7-12700 | RTX 4090, 24 GB | 123 GiB |
| `ripper` | AMD Threadripper PRO 7965WX | CPU workloads | 251 GiB |

These are shared hosts. Check available memory and GPU use with `free -h` and `nvidia-smi` before placing a job. Use [SSH aliases](../user-guide/onboard/access.md#ssh) for access.

## Storage

| Unit | Volume capacity | Compute path |
| --- | --- | --- |
| DS1823xs+ | 111.7 TiB, volume 2 | `/home/NAS/house/$USER-$(id -u)`, personal workspace |
| DS923+ | 83.7 TiB, volume 1 | `/home/NAS/data`, shared read-only inputs |
| Local disk | Check `df -h "$HOME"` on the selected host | `$HOME`, unique to the host |

Capacity describes the shared volume. For quotas and effective permissions see [storage checks](../user-guide/storage/overview.md).

## Network topology

![Member access, lab services and shared storage](infra-topo.svg)

Use the jump host for SSH to all four compute hosts. Use UniFi VPN for DSM. The Portal is available over public HTTPS. NFS traffic stays between the compute hosts and storage. See [service routing](../maintainer/admin/infrastructure/dns.md).
