# NAS access for a lab account

Confirm that both NAS appliances resolve the LDAP user and `team` group. Compare the numeric user and group IDs with `id YOUR_UID` on a compute host. Check [NFS client access](../../services/nas/nas-webui.md#nfs-exports) separately from member permissions.

## Assign permissions

| Appliance | Member access |
| --- | --- |
| [Home NAS](https://lab.wangup.org/services/nas/home) · DS1823xs+ | Ask the member to open **File Station → home** once. Their own folder under `/volume2/homes` must remain writable. Grant access to other members’ shared folders only as approved. |
| [Data NAS](https://lab.wangup.org/services/nas/data) · DS923+ | Grant read access to `/volume1/Data`. Keep `/volume1/homes` retired. |
| Project exports | Confirm the group and read/write policy with the project owner. |

A container SSH session can lose supplementary groups. When a member can read an approved path on the host but the same path fails inside the container, compare their numeric UID, groups and mounts in both sessions first. The [lab Compose example](../../../user-guide/containers/lab-images.md#recommended-compose-file) uses `keep-id` and `keep-groups`.

If group access is insufficient, open **Control Panel → Domain/LDAP → LDAP user**, edit the member and select **Permissions**. Check the entry for that user even if the group already shows read access.

- On **DS1823xs+**, grant the individual **Read only** access to `homes` if needed for approved sharing. Check the ACL of the specific shared folder. Preserve write access to the member’s own `home` and check that unrelated private folders remain inaccessible.
- On **DS923+**, use the individual **Read only** setting for `Data` if needed. Do not enable the retired `homes` share.

## Check from the member’s session

Run on the compute host and again inside the member’s container.

```bash
id
stat -c '%u:%g %A %n' "/home/NAS/house/$USER-$(id -u)" /home/NAS/data
findmnt -T "/home/NAS/house/$USER-$(id -u)" -o SOURCE,TARGET,FSTYPE,OPTIONS
findmnt -T /home/NAS/data -o SOURCE,TARGET,FSTYPE,OPTIONS
```

Verify the member can save a file in their own workspace and read a known file in the approved share. Confirm the data mount is read-only. For missing mounts, check [host provisioning](../new-node/new-node.md#storage-and-containers) before changing DSM permissions.
