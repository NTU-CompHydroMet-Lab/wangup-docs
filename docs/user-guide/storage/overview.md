# Storage overview

## Locations

| Path on a compute host | Backing store | Use |
| --- | --- | --- |
| `/home/NAS/house/$USER` | DS1823xs+ | Your shared projects, checkpoints and results |
| `/home/NAS/data` | DS923+ | Shared datasets, read-only |
| `$HOME` | Local disk | Dotfiles, environments, caches and scratch |

Project shares require separate access. [NAS capacity](../../infrastructures/computing-specs.md#storage) is shared across members.

## Managing files

Before writing to the NAS, [open your DSM home](synology.md#file-station) once. Then check the mounts on the compute host.

```bash
(cd "/home/NAS/house/$USER" && findmnt -T . -o SOURCE,FSTYPE,OPTIONS)
(cd /home/NAS/data && findmnt -T . -o SOURCE,FSTYPE,OPTIONS)
```

Expect NFS for both paths, with `rw` for your workspace and `ro` for shared data. **If you see a local filesystem, stop before writing.** Send the hostname, path and mount output to a maintainer.

Use `du -sh "/home/NAS/house/$USER/projects"` for project usage. File-system free space and your DSM quota can differ.

## Speed

Read large sequential files directly. For many small random reads, benchmark a representative subset on local scratch. Keep a copy of important outputs on shared storage before switching machines. Keep package caches and virtual environments local.

## Data safety

Keep code and environment definitions in version control with a remote copy. Keep an independent copy of irreplaceable data. Service backups cover infrastructure state. Do not rely on them to recover a personal file.

## Privacy

Use `id` and `getfacl /path/to/project` to check group membership and effective access. Confirm the audience before sharing results. Never store private keys or API credentials in a shared project folder.
