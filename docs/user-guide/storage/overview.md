# Storage overview

## Locations

Home NAS names your folder `username-uid`. Run `echo "/home/NAS/house/$USER-$(id -u)"` on **3080** to see your path. Your laptop may have a different username and numeric ID.

| Path on a compute host | Backing store | Use |
| --- | --- | --- |
| `/home/NAS/house/$USER-$(id -u)` | DS1823xs+ | Your shared projects, checkpoints and results |
| `/home/NAS/data` | DS923+ | Shared datasets, read-only |
| `$HOME` | Local disk | Dotfiles, environments, caches and scratch |

Project shares require separate access. [NAS capacity](../../infrastructures/computing-specs.md#storage) is shared across members.

## Managing files

On first use, [connect to the VPN](../onboard/access.md#vpn) and [open your personal folder](synology.md#file-station). You can then access the same files over SSH without the VPN.

??? question "Is this folder on the NAS?"

    ```bash
    (cd "/home/NAS/house/$USER-$(id -u)" && findmnt -T . -o SOURCE,FSTYPE,OPTIONS)
    (cd /home/NAS/data && findmnt -T . -o SOURCE,FSTYPE,OPTIONS)
    ```

    Both paths should use NFS. The client may show `rw` even when the NAS restricts writes. Save results in your personal folder. If you see local storage, contact a maintainer before writing.

Use `du -sh "/home/NAS/house/$USER-$(id -u)/projects"` for project usage. File-system free space and your DSM quota can differ.

## Speed

Read large sequential files directly from the NAS. For many small random reads, stage a subset in `$HOME`. Keep package caches and environments local.

## Data safety

Lab service backups do not cover your personal projects. Keep an independent copy of irreplaceable files.

## Privacy

Share the project folder only with its intended collaborators. Keep private keys and API credentials outside shared folders.
