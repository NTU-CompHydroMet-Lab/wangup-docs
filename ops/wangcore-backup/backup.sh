#!/bin/bash
source /usr/local/lib/wangcore-backup/common.sh
trap 'echo "Backup failed at ${BASH_SOURCE[0]}:$LINENO" >&2' ERR
restic snapshots --latest 1
mountpoint -q /home || die "Missing /home"
available=$(df -BG --output=avail /home | tail -1 | tr -dc 0-9)
(( available >= 300 )) || die "Less than 300 GiB available in /home"
work=/home/.wangcore-backup
mkdir -p -m 700 "$work"
[[ ! -L $work && $(stat -c %u:%a "$work") == 0:700 ]] || die "Unsafe staging directory"
stage=$work/export
mkdir "$stage" || die "Check leftover $stage"
trap 'rm -rf --one-file-system -- "$stage"' EXIT
docker ps -aq | xargs -r docker inspect --format \
    '{"name":{{json .Name}},"image":{{json .Config.Image}},"id":{{json .Image}},"mounts":{{json .Mounts}}}' \
    > "$stage/containers.jsonl"
docker volume ls -q | xargs -r docker volume inspect --format '{{json .}}' > "$stage/volumes.jsonl"
python3 - "$stage/volumes.jsonl" > "$stage/paths" <<'PY'
import json, sys
for line in open(sys.argv[1]):
    v = json.loads(line)
    if v["Driver"] != "local" or v["Options"] or v["Mountpoint"] != "/var/lib/docker/volumes/"+v["Name"]+"/_data":
        raise ValueError("Review Docker volume " + v["Name"])
    print(v["Mountpoint"])
PY
# InfluxDB has its own snapshot, see influx-backup.sh.
for service in openldap postgresql harbor redis; do
    source "$base/services/$service.sh"
done
python3 "$base/services/sqlite.py" "$stage"
paths=(/home/user/docker "$stage" /etc/ssh /etc/sssd /etc/netplan /etc/systemd/system
       /etc/nsswitch.conf /etc/pam.d /etc/fstab /etc/hostname /etc/auto.master /etc/autofs.conf)
for path in /etc/{docker,auto.master.d,hosts,subuid,subgid,sudoers,sudoers.d,ssl/certs/ca-certificates.crt} /usr/local/share/ca-certificates; do
    if [[ -e $path ]]; then paths+=("$path"); fi
done
check_mount
pending="pending-$(cat /proc/sys/kernel/random/uuid)"
restic backup --host wangcore --tag "$pending" --one-file-system \
    --exclude-file "$base/excludes.txt" --files-from-verbatim "$stage/paths" "${paths[@]}"
restic check
restic tag --host wangcore --tag "$pending" --set core-daily
restic forget --host wangcore --tag core-daily --group-by host,tags \
    --keep-daily 14 --keep-weekly 8 --keep-monthly 6 --prune
