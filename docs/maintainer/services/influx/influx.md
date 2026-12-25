# Sensors and RainGauge

The USB instruments connect to **Ripper**. Collectors write to `https://influxdb.lab.wangup.org` through Infra 101. Data 102 runs the database and RainGauge API. The collectors do not need direct access to 102.

| Public-facing hostname | Backend from 101 | Healthy response |
| --- | --- | --- |
| `influxdb.lab.wangup.org` | `http://10.67.30.102:8086/health` | `status: pass` |
| `raingauge.lab.wangup.org` | `http://10.67.30.102:8001/healthz` | `status: ok` |

On 102, Docker publishes the ports on `10.67.30.102`. The pre-DNAT rules in `/etc/wangup-data.nft` allow source `10.67.30.62` on `ens18`. A direct timeout from a laptop is expected.

## Missing data

1. From 101 compare the two health checks with the [Traefik routes](../traefik/traefik.md#route-sources). For Parsivel, compare `/parsivel/status` on RainGauge with the latest InfluxDB sample.
2. If samples stopped arriving, check the affected collector on Ripper. A working API can serve historical plots while the sensor is offline.
3. If new samples exist, compare the requested time range, timezone and data source in Grafana or the API. Wangbot uses the internal RainGauge endpoint `http://10.67.30.102:8001`. Keep one bot instance active.

## USB collectors

| Instrument | Unit on Ripper |
| --- | --- |
| Tipping bucket | `wangup-tbrg.service` |
| Wind | `wangup-wind.service` |
| WS100 | `wangup-ws100.service` |
| Parsivel | `wangup-parsivel.service` |
| Pluvio | `wangup-pluvio.service` |

Match `/dev/serial/by-id/` to `collector_adapters` in `inventory/group_vars/collectors.yml`. The Quadlets live in `/etc/containers/systemd/`. A USB port number can change after a reboot. Keep one writer per instrument and confirm a new timestamp after service work.
