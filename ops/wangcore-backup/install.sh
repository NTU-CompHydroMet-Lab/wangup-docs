#!/bin/bash
set -Eeuo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
[[ $EUID == 0 && $(hostname -s) == wangcore ]] || exit 1
cd "$(dirname "$0")"
for tool in docker restic openssl python3 flock gzip; do command -v "$tool"; done
base=/usr/local/lib/wangcore-backup
install -d -m 755 "$base" "$base/services"
install -m 755 backup.sh influx-backup.sh restore.sh "$base/"
install -m 644 common.sh excludes.txt "$base/"
install -m 644 services/*.sh services/sqlite.py "$base/services/"
install -d -m 700 /etc/restic
if [[ ! -e /etc/restic/environment ]]; then
    printf '%s\n' RESTIC_REPOSITORY=/mnt/backup/wangsystem/backup/restic/wangcore \
        RESTIC_PASSWORD_FILE=/etc/restic/password > /etc/restic/environment
fi
if [[ ! -e /etc/restic/password ]]; then
    [[ ! -e /mnt/backup/wangsystem/backup/restic/wangcore ]] || {
        echo "Existing repository. Recover the password from escrow."; exit 1;
    }
    openssl rand -hex 32 > /etc/restic/password
fi
chmod 600 /etc/restic/{password,environment}
source "$base/common.sh"
for dir in "$share/backup" "$share/backup/restic" "$RESTIC_REPOSITORY"; do
    [[ ! -L $dir ]] || die "Unexpected symlink $dir"
    if [[ ! -d $dir ]]; then mkdir -m 700 "$dir"; fi
done
if [[ ! -e $RESTIC_REPOSITORY/config ]]; then
    [[ -z $(ls -A "$RESTIC_REPOSITORY") ]] || die "Repository directory not empty"
    restic init
fi
restic snapshots --latest 1
testdir=$(mktemp -d /var/tmp/wangcore-test.XXXXXXXX)
trap 'rm -rf -- "$testdir"' EXIT
openssl rand -hex 32 > "$testdir/test"
tag=smoke-${testdir##*.}
restic backup --tag "$tag" "$testdir/test"
restic restore latest --tag "$tag" --target "$testdir/result" --verify
cmp "$testdir/test" "$testdir/result$testdir/test"
echo "NAS restore OK. Escrow /etc/restic/password separately."
install -m 644 systemd/{restic,influx}-backup.{service,timer} /etc/systemd/system/
systemctl daemon-reload
flock -u 9
systemctl enable --now restic-backup.timer influx-backup.timer
systemctl start --no-block restic-backup.service
systemctl list-timers restic-backup.timer influx-backup.timer
