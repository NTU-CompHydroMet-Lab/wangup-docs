# DNS and service routing

Beast provides internal answers. Public DNS publishes the approved edge names. Use a service hostname for HTTPS so that TLS and Traefik select the intended site.

## Entry points

### Research websites

A member request reserves a single label under `custom.wangup.org`. Wildcard DNS sends requests to the edge. Traefik uses a shared DNS-01 certificate for `*.custom.wangup.org` and a separate Host rule for each approved site. An unpublished name can pass TLS and still return 404. The certificate does not cover the parent or nested names.

For [self-service sites](../../../user-guide/containers/publish.md), the gateway checks the owner of each backend TCP connection. The restricted local account is independent of the member account. Team and Personal sites also need the access gate and protected host ports. Test both denied access and successful access. Removing a website leaves the backend running and the wildcard certificate in place.

### Other entry points


| Client | Entry | Destination |
| --- | --- | --- |
| Public web | Approved HTTPS names → Beast WAN 443 | Infra 101 → Traefik → service |
| Portal | `lab.wangup.org` | Public via Beast or internal via `10.67.30.62`. Both require sign-in and MFA. |
| Zotero | `zotero.lab.wangup.org` | Traefik → DS1823 WebDAV on HTTPS 5006. NAS credentials required. |
| Compute | `registry.lab.wangup.org` and `ldap.lab.wangup.org` | Infra `10.67.30.62` on HTTPS and LDAPS respectively |
| Members | `ssh.lab.wangup.org` TCP 2222 | Beast WAN or VPN → Bastion `10.67.40.110:2222` |
| Administrators | Management VPN | PVE `10.67.30.10:8006` and approved management SSH endpoints |
| VPN and monitoring | `wangup26.synology.me` / `wangup.synology.me` | `nas1823.lab.wangup.org` / `nas923.lab.wangup.org` → `10.67.20.182` / `10.67.20.139` |

UniFi One-Click VPN uses `192.168.9.0/24`. Route the three lab subnets (`10.67.20.0/24`, `10.67.30.0/24`, `10.67.40.0/24`), the apex `lab.wangup.org`, its subdomains and the two NAS names through Beast. VPN clients query `10.67.20.1` for lab names. Check both the system resolver and a direct query. DNS can return an internal IP even when the client lacks a route or permission. Keep NAS aliases aligned with the certificate names.

After recreating the VPN server, compare its actual client subnet with guest management rules and DSM firewall rules. Recheck admin source assignments on Beast before relying on them. Test member HTTPS and management SSH separately. See [PVE networking](../../hardwares/network/network.md).

## Compute and bastion

| Target | Address |
| --- | --- |
| `up3080` | `10.67.20.236` |
| `up3090` | `10.67.20.64` |
| `up4090` | `10.67.20.91` |
| `ripper` | `10.67.20.100` |

Bastion requires `team` membership and a public key from SSSD. It denies `guests` and `graduate` even when the account also belongs to `team`.

For member forwarding, allow TCP to exactly these four IPs. Match the same destinations in Beast, the guest outbound firewall and the member sshd [PermitOpen](https://man.openbsd.org/sshd_config#PermitOpen) setting. Use a literal IP and `:*` for each destination. Keep `MaxSessions 0` and `AllowTcpForwarding local`. The public entry remains TCP 2222.

Every authenticated member can attempt to reach any listener on those addresses. Check exposed ports with `ss -lnt` on the compute hosts. Bind private tools to loopback. Protect management services and exporters with host firewall rules and service authentication. Test a member login to port 22 and a known published container SSH port. Confirm that an interactive bastion shell and forwarding to NAS and PVE remain blocked.

Bastion also needs LDAPS to Infra. Its management SSH service on 22 is separate. Confirm the return route to the bastion on each compute host.

## Data services

Collectors and API clients use `https://influxdb.lab.wangup.org` and `https://raingauge.lab.wangup.org`. Traefik on Infra forwards to Data `10.67.30.102` on TCP 8086 and 8001. Permit these backend ports from Infra. Keep Grafana, Prometheus and Wangbot on the internal path.

## Checks

On a compute host, compare system lookups with Beast. Check the registry response and the interface selected for return traffic.

```bash
getent ahostsv4 registry.lab.wangup.org
dig +short @10.67.20.1 registry.lab.wangup.org
curl -sS -o /dev/null -w '%{remote_ip} %{http_code}\n' https://registry.lab.wangup.org/v2/
ip route get 10.67.40.110
```

An unauthenticated registry challenge can return HTTP 401. Test an authorized pull separately. From Infra, check `/health` on port 8086 and `/healthz` on 8001. A healthy backend with an HTTPS error points to the router, certificate or upstream configuration.
