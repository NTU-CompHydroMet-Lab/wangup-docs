# Service backups and recovery

Use the [NAS export map](../../services/nas/nas-webui.md#nfs-exports) and the schedule below to check coverage. **Verify the most recent completed snapshot at the destination.** A timer or a local snapshot alone does not confirm an off-host copy.

| VM | Timer on guest | Taipei schedule | Completed tag | Intended NAS export |
| --- | --- | --- | --- | --- |
| Infra 101 | `wangup-backup.timer` | Daily 03:00 | `core-daily` | `/volume2/wangsystem` |
| Data 102 | `wangup-backup.timer` | Sunday 05:00 | `influx-daily` | `/volume2/sensors` |
| Services 103 | `wangresearch-backup.timer` | Daily 04:00 | `research-daily` | `/volume2/services` |

Times are the configured schedules, including the weekly Data job despite its tag name. Check the next actual run on the guest. Services creates an encrypted local snapshot. Verify the NAS copy independently. Keep one scheduler per workload.

## Verify a backup

1. On the responsible VM, inspect `systemctl list-timers --all` and the service corresponding to the timer. Check `journalctl -u UNIT.service`, replacing `UNIT` with the timer basename.
2. The jobs mount NAS shares only during a run in a private mount namespace. Check the source inside that namespace or use a separate read-only mount for verification. An idle guest normally has no backup mount.
3. In the authorized backup environment use `restic snapshots --latest 1`. Compare the host, paths, tags and timestamp against the workload. Exclude pending tags. For Data, require `influx-daily` with the InfluxDB export. The `config-cutover` tag only covers Compose files.
4. Schedule repository integrity checks and a sample restore. A successful timer alone cannot confirm the contents or recoverability of a snapshot.

## Restore drill

Keep recovery credentials outside the repository. Select an explicit snapshot, inspect its paths with `restic ls SNAPSHOT_ID` and restore a small representative file to an empty, restricted directory. Verify the file using the relevant application. Protect restored data as carefully as production.

For identity recovery, check the LDAP data and configuration, Authelia database and encryption material, and Portal identity links together. Verify the Portal export is enabled and the selected snapshot contains `sqlite/wangup-portal/portal.sqlite3`. Its volume is separate from the Compose checkout. The export retains member links, notices and events while excluding sessions and pending account changes.

Check an InfluxDB export against its manifest. For research services, verify each PgSTAC database and the availability of the dataset paths referenced by its catalog. Reconcile changes since the snapshot before switching traffic. Keep duplicate jobs and notifications disabled during recovery.

Record the snapshot ID, scope, restore destination, verification result and recovery time in private operations notes. Follow the [Restic restore guide](https://restic.readthedocs.io/en/stable/050_restore.html) for selective restores.
