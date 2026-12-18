#!/bin/bash
# InfluxDB and raingauge, kept out of core-daily because the export takes hours.
# Waits up to six hours for a running core backup.
lock_wait=21600
source /usr/local/lib/wangcore-backup/common.sh
trap 'echo "Backup failed at ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
mountpoint -q /home || die "Missing /home"
available=$(df -BG --output=avail /home | tail -1 | tr -dc 0-9)
(( available >= 300 )) || die "Less than 300 GiB available in /home"
work=/home/.wangcore-backup
mkdir -p -m 700 "$work"
[[ ! -L $work && $(stat -c %u:%a "$work") == 0:700 ]] || die "Unsafe staging directory"
stage=$work/influx-export
mkdir "$stage" || die "Check leftover $stage"
trap 'rm -rf --one-file-system -- "$stage"' EXIT
source "$base/services/influxdb.sh"
check_mount
pending="pending-$(cat /proc/sys/kernel/random/uuid)"
restic backup --host wangcore --tag "$pending" --one-file-system --exclude-file "$base/excludes.txt" \
    "$stage" /home/user/docker/influxdb /home/user/docker/raingauge
restic check
restic tag --host wangcore --tag "$pending" --set influx-daily
restic forget --host wangcore --tag influx-daily --group-by host,tags \
    --keep-daily 14 --keep-weekly 8 --keep-monthly 6 --prune
