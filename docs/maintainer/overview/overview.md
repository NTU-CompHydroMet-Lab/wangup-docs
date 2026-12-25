# Maintainer overview

Use the **management VPN** for [Proxmox VE](https://pve.lab.wangup.org:8006/) and VM administration. The [member jump host](../../user-guide/onboard/access.md#ssh) forwards connections to compute machines only.

## Infrastructure

| System | Address | Where to look |
| --- | --- | --- |
| Beast | `10.67.20.1` · `10.67.30.1` · `10.67.40.1` | [DNS, DHCP, VPN and forwarding](../admin/infrastructure/dns.md) |
| PVE | `10.67.30.10:8006` | [Guest NICs and VLANs](../hardwares/network/network.md) |
| Infra 101 | `10.67.30.62` | [Traefik](../services/traefik/traefik.md), [identity and Portal](../services/ldap/ldap-server.md), [Harbor](../services/harbor/harbor-registry.md), [monitoring](../services/monitoring.md) and Wangbot |
| Data 102 | `10.67.30.102` | [InfluxDB and RainGauge](../services/influx/influx.md) |
| Services 103 | `10.67.30.103` | [STAC APIs, browsers and project databases](../services/traefik/traefik.md#research-services) |
| Bastion 110 | `10.67.40.110` | [Member forwarding on 2222 and management SSH on 22](../hardwares/network/network.md#bastion) |
| Ripper | `10.67.20.100` | [USB collectors](../services/influx/influx.md#usb-collectors) and CPU jobs |
| NAS | `10.67.20.182` · `10.67.20.139` | [DSM aliases and NFS exports](../services/nas/nas-webui.md) |

## Operations

| Symptom or task | Start here |
| --- | --- |
| Add, recover or retire an account | [Account lifecycle](../admin/new-account/new-account.md) · [NAS permissions](../admin/new-account/storage.md) |
| MFA works but Portal access fails | [Identity mapping and write eligibility](../services/ldap/ldap-server.md#portal-access) |
| SSH works on the host but fails in a container | [Forwarding path](../hardwares/network/network.md#bastion) · [Published SSH port](../../user-guide/onboard/development.md#containers) |
| Registry fails after a reboot | [Harbor startup order](../services/harbor/harbor-registry.md) |
| Dashboard stopped updating | [Prometheus targets](../services/monitoring.md) · [Sensor freshness](../services/influx/influx.md) |
| Host or NAS replacement | [Compute node](../admin/new-node/new-node.md) · [NAS exports](../services/nas/nas-webui.md#nfs-exports) · [Capacity](../../infrastructures/computing-specs.md) |
| Recovery or handover | [Backup schedules and restore checks](../admin/infrastructure/docker-backup.md) · [Maintainer contact](../team.md) |

## Management access

From the private `wangup-ansible` checkout, use `ssh -F inventory/ssh_config.vpn wangup-pve` for the hypervisor or append the VM ID, e.g. `ssh -F inventory/ssh_config.vpn wangup-pve-101` for Infra. Guest hostnames can retain the suffix `-stage`. Identify a running workload by VM ID and address before changing it.

Migration playbooks can replace live disks or data. Use the service checks above for routine diagnosis. Keep credentials, recovery locations and incident records in the private operations handoff.
