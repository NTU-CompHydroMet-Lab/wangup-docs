# DNS and service URLs

**Migration plan, 2026-12-18.** Data runs on Ripper. Keep current routes until the Beast addresses are reachable. All short labels below are under `lab.wangup.org`.

## Service names and backend names

| Consumer | Endpoint | Destination |
|---|---|---|
| Collectors, InfluxDB UI | `https://influxdb.lab.wangup.org` | Traefik → Data TCP 8086 |
| API clients | `https://raingauge.lab.wangup.org` | Traefik → Data TCP 8001 |
| Grafana UI | `https://grafana.lab.wangup.org` | Traefik → Grafana on Infra |
| Traefik and Grafana | `http://sensor.lab.wangup.org:8086` | Data directly |
| Traefik and Wangbot | `http://sensor.lab.wangup.org:8001` | Data directly |
| Prometheus | `sensor.lab.wangup.org:8086` | InfluxDB scrape target |

Keep the public HTTPS names and certificates. Point Traefik upstreams directly at Data to avoid routing back into Traefik. Internal HTTP retains the current trust model. Restrict both ports to Infra and review encryption before crossing untrusted networks.

## Split DNS

| Record | Cloudflare / external | Lab resolver / internal |
|---|---|---|
| Approved HTTPS services | Keep the existing 3090 HAProxy entry during migration | Use the private HTTPS entry after testing direct access |
| `registry` | Keep external Harbor access | Use the private entry for large transfers |
| `infra` | No new public record | `10.67.30.62` (proposed) |
| `sensor` | No new public record | `10.67.30.102` (Data) |
| `services` | No new public record | `10.67.30.103` (Research) |
| `nas1823`, `nas923` | Review existing records | After the Beast move use `10.67.20.182` and `10.67.20.139` |

The Ripper guests use `192.168.250.101` (Infra), `.102` (Data) and `.103` (Research). These DNS names leave Ansible inventory and Restic host IDs unchanged. Beast currently answers `sensors` (plural) with `10.67.30.102`; add the singular `sensor` record before switching any client.

## NAS permissions at cutover

| Share | Client | Access |
|---|---|---|
| DS1823xs+ `/volume1/sensors` | `10.67.30.102` | RW for Sensor backups |
| DS1823xs+ `/volume1/services` | `10.67.30.103` | RW for Services backups |
| DS1823xs+ `/volume2/wangsystem` | Future Infra IP | RW for Infra backups |
| DS923+ `/volume1/Data` and `/volume1/homes` | `10.67.30.103` | RO for IMERG and ERA5. Prefer dedicated dataset exports where feasible. |

Ripper still uses `/volume2/wangsystem`. Keep the old snapshots accessible to the recovery operator. Switch the backup destinations separately from recovery sources. Verify the new repositories before retiring the WangCore Research copy job.

A public wildcard may answer for private names. Test the actual answers inside and outside. Avoid overriding the entire zone. Keep OnlineJudge out of this change.

## Cutover checklist

1. Verify new samples on Data, API responses, Grafana, Prometheus and Data backup. Save current DNS answers, hosts overrides and the working Ansible inventory.
2. Check which DNS servers Infra, its containers, Compute and VPN clients use. Beast records only help clients that query Beast or a forwarding resolver. Keep inventory IPs until internal DNS works.
3. Check `sensor` and `services` from the internal resolver. Test from Infra and each consumer. Separate the backend DNS name from Ansible SSH, firewall and bind IPs. Update the endpoint assertions and Prometheus acceptance target together.
4. Test HTTPS with the intended private entry before overriding each public service name. Verify TLS, routing and client IP handling through the temporary HAProxy setup. Remove matching hosts overrides one machine at a time after DNS works. Check Harbor with a real Podman pull.
5. If checks fail, restore previous DNS answers and hosts overrides. Reapply the working numeric backend for the active database. Never restart the retired database to fix DNS.

```bash
dig @"${RESOLVER:?set RESOLVER}" sensor.lab.wangup.org A +short
getent ahostsv4 sensor.lab.wangup.org services.lab.wangup.org
curl -fsS http://sensor.lab.wangup.org:8086/health
curl -fsS http://sensor.lab.wangup.org:8001/healthz
curl -fsS --resolve influxdb.lab.wangup.org:443:"${ENTRY_IP:?set ENTRY_IP}" https://influxdb.lab.wangup.org/health
```
