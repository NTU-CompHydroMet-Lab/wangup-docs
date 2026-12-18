# Docker Backup

On `wangcore`, `docker-backup.timer` mirrors `/home/user/docker/` to `/mnt/hdd/docker/` hourly. The ext4 backup disk mounts at `/mnt/hdd` by UUID `988a6be8-a6a2-48f3-abc7-ce9c48f15771`.

## systemd units

Store the unit files directly in `/etc/systemd/system/` so systemd can load them at boot before the separate `/home` filesystem mounts.

```ini linenums="1" title="/etc/systemd/system/docker-backup.service"
[Unit]
Description=Backup ~/docker to /mnt/hdd/docker

[Service]
Type=oneshot
ExecStart=rsync -a --delete /home/user/docker/ /mnt/hdd/docker/
```

```ini linenums="1" title="/etc/systemd/system/docker-backup.service.d/mounts.conf"
[Unit]
RequiresMountsFor=/home/user/docker /mnt/hdd
ConditionPathIsMountPoint=/mnt/hdd
```

```ini linenums="1" title="/etc/systemd/system/docker-backup.timer"
[Unit]
Description=Run docker backup hourly

[Timer]
OnCalendar=hourly
Persistent=true

[Install]
WantedBy=timers.target
```

## Run and verify

Preview changes before the first run or after a long pause. `--delete` propagates deletions to the backup disk, and `Persistent=true` can trigger a run immediately when the timer starts.

```bash linenums="1"
findmnt --mountpoint /mnt/hdd
sudo rsync -an --delete --itemize-changes /home/user/docker/ /mnt/hdd/docker/
sudo systemctl daemon-reload
sudo systemctl enable --now docker-backup.timer
journalctl -u docker-backup.service -n 20 --no-pager
```

Look for `Finished docker-backup.service`. [Exit 24](https://www.samba.org/ftp/rsync/rsync.1.html#EXIT_VALUES) means a source file vanished during the copy. Back up Docker volumes separately. For databases, use native backups or stop the database before copying its data directory.

## Daily Restic backup

On physical `wangcore`, run `sudo bash /home/user/docker/backup/install.sh` to install a root-owned copy, test a NAS restore and start the first backup. Keep the source in `ops/wangcore-backup/` in sync with the deployed scripts. Store **`/etc/restic/password` separately in the admin password manager before reinstalling Core**.

- The timer runs at 03:00 Taipei time. Keep 14 daily, 8 weekly and 6 monthly recovery points.
- The repository is `/mnt/backup/wangsystem/backup/restic/wangcore`. The job requires the writable DS1823 NFS export `/volume2/wangsystem`. If LDAP is down, mount the export manually at the same path from an authorized host.
- Each snapshot includes the Docker tree, local volume data, mount inventory and selected host configuration. Native exports replace the live database paths listed in `excludes.txt`. Research NAS mounts and container images are outside scope.
- Reserve at least 300 GiB free on `/home` for temporary exports. Review `/home/.wangcore-backup/export` after an interrupted job. A leftover directory blocks the next run.

```bash
systemctl list-timers restic-backup.timer
sudo journalctl -u restic-backup.service -n 40 --no-pager
sudo /usr/local/lib/wangcore-backup/restore.sh
sudo /usr/local/lib/wangcore-backup/restore.sh SNAPSHOT_ID /home/restore-test
```

The helper lists completed snapshots and restores into a new directory. For disaster recovery, install Restic, mount the share, recover the password file and set `RESTIC_REPOSITORY` and `RESTIC_PASSWORD_FILE` from `install.sh`. Use `restic snapshots --tag core-daily` and `restic restore SNAPSHOT_ID --verify --target /home/restore-test` on the recovery host.

Rehearse in an isolated VM. Under the restore target, use `home/.wangcore-backup/export/` for SQL dumps, LDAP configuration and data LDIFs, Redis RDBs, InfluxDB backups and SQLite copies. Recreate volumes using `containers.jsonl` and `volumes.jsonl`. Check PostgreSQL collation compatibility for `local_pgdb`. Pause writers before the final migration backup so Harbor metadata and registry blobs agree. Live monitoring files may require recovery on startup.
