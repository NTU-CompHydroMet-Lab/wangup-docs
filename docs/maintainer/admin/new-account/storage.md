# NAS access for a lab account

1. In DSM, confirm the LDAP user and the `team` group resolve. Use the directory reader provisioned by the administrator for the NAS bind. Keep its credentials in the managed secret store.
2. On the home NAS, check the user's own home directory. On the data NAS, check read access to the shared dataset folder. Grant access to project exports separately.
3. From a compute host, check the effective UID and the filesystem behind each path as the member. Repeat the read check inside their rootless container if needed.

```bash
id
for path in "/home/NAS/house/$USER" /home/NAS/data; do
    stat "$path" && findmnt -T "$path" -o SOURCE,TARGET,FSTYPE,OPTIONS
done
```

If the host works but a container fails, compare its UID, supplementary groups and bind mounts before changing the NAS ACL. See [storage paths](../../../user-guide/storage/overview.md) and [compute provisioning](../new-node/new-node.md).
