# Quick reference

Set up [SSH through the jump host](onboard/access.md#ssh) once. Use the same host names in your terminal and VS Code.

## Servers

| Connect | Resource |
| --- | --- |
| `ssh up3080` | RTX 3080, 10 GB |
| `ssh up3090` | RTX 3090 Ti, 24 GB |
| `ssh up4090` | RTX 4090, 24 GB |
| `ssh ripper` | Threadripper, CPU only |

[CPU, RAM and network layout](../infrastructures/computing-specs.md) · [Shared resource rules](rules-of-conduct.md)

## Storage paths

| On a compute host | Use |
| --- | --- |
| `/home/NAS/house/$USER-$(id -u)` | Personal projects and results shared across hosts |
| `/home/NAS/data` | Shared inputs, read-only |
| `$HOME` | Per-host tools, cache and scratch |

[Upload a project](storage/transfer.md) from your laptop.

```bash
nas=$(ssh up3080 'cd "/home/NAS/house/$USER-$(id -u)" && pwd -P')
rsync -avP ./project/ "up3080:${nas:?}/project/"
```

## Lab images

The [development example](onboard/development.md) runs service `dev` on `up3080`. Run commands on that host unless indicated.

| Task | Command |
| --- | --- |
| Log in to Harbor | `podman login registry.lab.wangup.org` |
| Start the environment | `podman compose up -d` |
| Connect from your laptop | `ssh -p 12345 up3080` with your published port and host |
| Check state and logs | `podman compose ps` and `podman compose logs dev` |
| Install locked dependencies inside the container | `uv sync --frozen` |
| Keep an interactive host session | `tmux new -s work`, then `tmux attach -t work` to reconnect |

## Services

- [Publish a website](containers/publish.md) with a lab URL and optional Portal sign-in.
- [Portal](https://lab.wangup.org/account) for your email, SSH keys, password and two-factor authentication. No VPN required.
- [Home NAS](https://lab.wangup.org/services/nas/home) for projects and [Data NAS](https://lab.wangup.org/services/nas/data) for shared inputs. Both need [UniFi VPN](onboard/access.md#vpn).
- [Services](https://lab.wangup.org/services) for lab chat, the lab website and the [Zotero sync address](storage/synology.md#zotero).
- [Harbor](https://registry.lab.wangup.org/) for images, [Grafana](https://grafana.lab.wangup.org/) for dashboards and [GitHub](https://github.com/NTU-CompHydroMet-Lab) for repositories.
