# Quick reference

Set up [SSH through the jump host](onboard/access.md#ssh) once. Use the same host names in your terminal and VS Code.

## Servers

| Connect | Resource |
| --- | --- |
| `ssh up3080` | RTX 3080 Ti, 12 GB |
| `ssh up3090` | RTX 3090, 24 GB |
| `ssh up4090` | RTX 4090, 24 GB |
| `ssh ripper` | Threadripper, CPU only |

[CPU, RAM and network layout](../infrastructures/computing-specs.md) · [Shared resource rules](rules-of-conduct.md)

## Storage paths

| On a compute host | Use |
| --- | --- |
| `/home/NAS/house/$USER` | Personal projects and results shared across hosts |
| `/home/NAS/data` | Shared inputs, read-only |
| `$HOME` | Per-host tools, cache and scratch |

Copy a project from your computer with `rsync -avP ./project/ up3080:/home/NAS/house/YOUR_UID/project/`. Replace `YOUR_UID` with your lab username. See [transfers](storage/transfer.md).

## Lab images

Run these on the compute host in the [project directory](onboard/development.md). The example Compose service is named `dev`.

| Task | Command |
| --- | --- |
| Log in to Harbor | `podman login registry.lab.wangup.org` |
| Start the environment | `podman compose up -d` |
| Connect from your laptop | `ssh -p 12345 up3080` with your published port and host |
| Check state and logs | `podman compose ps` and `podman compose logs dev` |
| Install locked dependencies inside the container | `uv sync --frozen` |
| Keep an interactive host session | `tmux new -s work`, then `tmux attach -t work` to reconnect |

## Services

- [Portal](https://lab.wangup.org/account) for email, SSH keys, password and MFA settings. Sign in with MFA from any network.
- [Home NAS](https://wangup26.synology.me:5001/) and [data NAS](storage/synology.md) for DSM over VPN.
- [Harbor](https://registry.lab.wangup.org/) for images, [Grafana](https://grafana.lab.wangup.org/) for dashboards and [GitHub](https://github.com/NTU-CompHydroMet-Lab) for repositories. Each service enforces its own permissions.
