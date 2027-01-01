# NAS and NFS

| Appliance | Beast DNS | Address | Main role |
| --- | --- | --- | --- |
| DS1823xs+ | `wangup26.synology.me` → `nas1823.lab.wangup.org` | `10.67.20.182` | Home directories and service backups |
| DS923+ | `wangup.synology.me` → `nas923.lab.wangup.org` | `10.67.20.139` | Shared datasets |

Use the certificate hostname for [DSM](../../../user-guide/storage/synology.md). The quota exporter on 101 calls `https://wangup26.synology.me:5001/webapi/entry.cgi`. Fix the Beast alias if it resolves externally. Keep TLS verification enabled.

## NFS exports

| NAS | Export | Client and use |
| --- | --- | --- |
| DS1823xs+ | `/volume2/homes` | Four compute hosts, read/write. Personal path is `/home/NAS/house/$USER-$(id -u)`. |
| DS1823xs+ | `/volume1/Custom` | Research project only. Check the project's DSM ACL separately from the client subnet. |
| DS1823xs+ | `/volume2/wangsystem` | Infra 101 · `10.67.30.62` · backup |
| DS1823xs+ | `/volume2/sensors` | Data 102 · `10.67.30.102` · backup |
| DS1823xs+ | `/volume2/services` | Services 103 · `10.67.30.103` · retained Restic snapshots |
| DS1823xs+ | `/volume2/pve-backup` | PVE · four VM images per backup run |
| DS923+ | `/volume1/Data` | Compute and approved Infrastructure clients, read-only at `/home/NAS/data` |
| DS923+ | `/volume1/homes` | Retired. Keep unexported. Handle data recovery individually. |

??? example "Screenshot placeholder · DSM NFS permissions"
    ![DSM NFS permissions (placeholder)](../../../illustrations/screenshot-placeholder.svg)

    Show the DS923+ Data share with the client range and read-only privilege beside its separate folder permissions. Mask user and group lists.

## Access checks

Compute and storage share VLAN 20. For a denied mount check the NAS client rule, source IP and export path. For a mounted share with a denied file, check the member's UID, groups and [DSM permissions](../../admin/new-account/storage.md).

Infrastructure crosses Beast on TCP 2049. Check the VM's own address against the export. The hypervisor, Bastion and member VPN do not need NFS access for this workflow. A successful DSM login does not establish NFS access.
