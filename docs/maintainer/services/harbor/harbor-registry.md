# Harbor on Infra

`registry.lab.wangup.org` resolves internally to `10.67.30.62`. Check `/v2/` from a compute host. An anonymous **401** is the expected registry challenge. Confirm actual access with an [authorized pull](../../../user-guide/services/harbor.md).

## After a reboot

On 101, `wangup-harbor.service` starts the existing Compose project in `/home/user/docker/harbor`. It is a oneshot unit, so **active (exited)** is normal. Check container health separately.

```bash
systemctl status wangup-harbor.service
cd /home/user/docker/harbor && docker compose -p harbor ps -a
```

| Symptom | First check |
| --- | --- |
| Proxy returns 404 after boot | Check the Harbor proxy and its [Traefik route](../traefik/traefik.md). |
| Multiple containers failed with a syslog connection error | `harbor-log` must accept TCP on `127.0.0.1:1514` before the other containers start. Check the unit journal. |
| UI loads but a pull fails | Compare the exact repository, tag, digest and project membership. Check quota for pushes. |

Preserve the order in `tools/wangup-harbor.service`. The unit starts the log receiver, waits for the core services and then starts the remaining containers. Reserve `install.sh` for installation. Preserve the registry data, database, configuration and keys together during [recovery](../../admin/infrastructure/docker-backup.md).
