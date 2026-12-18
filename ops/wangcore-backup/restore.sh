#!/bin/bash
source /usr/local/lib/wangcore-backup/common.sh
if (( $# == 0 )); then
    exec restic snapshots --host wangcore --tag core-daily
fi
[[ $# == 2 && $1 =~ ^[a-f0-9]{8,64}$ && $2 == /* ]] || die "Usage: restore.sh SNAPSHOT_ID /new/directory"
restic cat snapshot "$1" >/dev/null
mkdir -m 700 -- "$2"
exec restic restore "$1" --target "$2" --verify --overwrite never
