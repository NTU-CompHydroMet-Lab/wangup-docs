# Monitoring

Open [Grafana](https://grafana.lab.wangup.org/) for trends. On Infra 101 the Compose project lives in `/home/user/docker/monitoring/`. Prometheus reads `prometheus/prometheus.yml`. Check actual samples as well as target health.

| On 101 | Check |
| --- | --- |
| `http://127.0.0.1:9090/api/v1/targets` | Job, scrape URL, health and last scrape error |
| `http://127.0.0.1:3000/api/health` | Grafana database status |
| `http://10.67.30.62:9099/metrics` | Harbor exporter |
| `http://10.67.30.102:8086/metrics` | InfluxDB exporter. Check [sensor freshness](influx/influx.md#missing-data) separately. |

## Compute

| Prometheus job | TCP | Hosts |
| --- | --- | --- |
| `node` | 9100 | All four |
| `fail2ban` | 9191 | All four |
| `cadvisor` | 9280 | All four |
| `smartctl` | 9633 | All four |
| `nut` | 9199 | 3090, 4090, Ripper |
| `gpu` | 9835 | 3080, 3090, 4090 |

Compare the [reserved compute IP](../admin/infrastructure/dns.md#compute-and-bastion) with the listener in `/etc/containers/systemd/` and the Prometheus target. Restrict exporter access to `10.67.30.62` on each host. Verify the host policy separately from Beast because [member forwarding](../hardwares/network/network.md#bastion) covers all TCP ports.

??? example "Screenshot placeholder · Prometheus targets"
    ![Prometheus targets (placeholder)](../../illustrations/screenshot-placeholder.svg)

    Show one compute target and its job, health and last scrape. Crop unrelated addresses and all alert annotations.

## NAS

`nas-fast` and `nas-slow` each poll both [NAS units](nas/nas-webui.md) via SNMP on UDP 161. Check all four targets. The `synology-quota` job uses a separate exporter and the DSM HTTPS API. An empty quota panel with healthy SNMP targets calls for a DSM check, including the TLS name, permissions and returned user samples.

Alertmanager handles operational alerts. Portal notices are published manually. A blank notice board says nothing about service health.
