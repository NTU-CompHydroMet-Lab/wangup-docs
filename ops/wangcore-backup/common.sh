#!/bin/bash
set -Eeuo pipefail
umask 077
export PATH=/usr/sbin:/usr/bin:/sbin:/bin
base=/usr/local/lib/wangcore-backup
share=/mnt/backup/wangsystem
die() { echo "$*" >&2; exit 1; }
(( EUID == 0 )) || die "Run as root"
exec 9>/run/wangcore-backup.lock
# Scripts that set lock_wait queue behind a running backup instead of failing.
if [[ -n ${lock_wait:-} ]]; then flock -w "$lock_wait" 9; else flock -n 9; fi ||
    die "Another backup or restore is active"
check_mount() {
    stat "$share/." >/dev/null
    case "$(findmnt -rn -M "$share" -t nfs,nfs4 -O rw -o SOURCE)" in
        nas1823.lab.wangup.org:/volume2/wangsystem|192.168.250.182:/volume2/wangsystem) ;;
        *) die "Expected writable DS1823 wangsystem export at $share" ;;
    esac
}
check_mount
source /etc/restic/environment
export RESTIC_REPOSITORY RESTIC_PASSWORD_FILE
[[ $RESTIC_REPOSITORY == "$share/backup/restic/wangcore" ]] || die "Unexpected repository"
[[ -s $RESTIC_PASSWORD_FILE ]] || die "Missing password file"
