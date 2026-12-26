# Traefik and research services

Beast routes HTTPS to **Infra 101**. Traefik chooses a router by hostname and path. Use the [service hostname](../../admin/infrastructure/dns.md#entry-points) when testing. A raw IP can produce a default 404 even when the site works.

## Route sources

On 101, start in `/home/user/docker/traefik/`.

| File or provider | Controls |
| --- | --- |
| `traefik.yml` | Entry points, providers and certificate resolver |
| `dynamic/sensors.yml` | [InfluxDB and RainGauge](../influx/influx.md) on 102 |
| `dynamic/research.yml` | STAC API and browser pairs on 103 |
| `dynamic/portal.yml` | Public HTTPS for `lab.wangup.org` → `wangup-portal-web:8000`. Portal enforces OIDC sign-in. |
| `dynamic/zotero.yml` | [Zotero sync](../../../user-guide/storage/synology.md#zotero) → `https://wangup26.synology.me:5006`. Only `/home/zotero/` and its direct child files use this route. |
| Docker labels | Routes defined alongside the corresponding Compose project |

The two Portal links at `/services/nas/home` and `/services/nas/data` require member sign-in. Traefik clears the incoming `X-WangUp-VPN` header. For those two paths only, it sets the header to `1` when the connection originates from the [UniFi VPN subnet](../../admin/infrastructure/dns.md#entry-points). Portal redirects the browser to a fixed DSM address or shows VPN instructions. DSM keeps its own firewall and account permissions. When recreating the VPN, verify the subnet in `portal.yml`, the two DNS answers, both routes and the off-VPN prompt.

For a TLS failure, check the certificate name and [DNS challenge](../../cloud/cloudflare/cloudflare.md). For a 404, check the router rule. For a 502 or 504, test the backend **from 101**. A redirect to Authelia can be the intended result on a protected route.

## Research services

The backend address is `10.67.30.103`. Names below are under `lab.wangup.org`.

| Name | API / browser ports | Project | Access |
| --- | --- | --- | --- |
| `cwa-stac` | 8105 / 8106 | `cwa-stac-db` | Authelia |
| `lab-stac` | 8115 / 8116 | `lab-stac` | Authelia |
| `pycon-stac` | 8125 / 8126 | `pycon-stac` | Public |
| `stac` | 8135 / 8136 | `stac-container-pipeline` | Static downloads disabled. Browser access alone does not prove assets are available. |

Check `/stac/collections` on the API port and `/` on the matching browser port. Keep the authorization proof of concept on loopback. The static file server can expose actual data as well as catalog metadata. Leave it stopped and keep retired [NAS exports](../nas/nas-webui.md#nfs-exports) closed.

## Route changes

Check the hostname, upstream, authentication middleware and source policy together. Verify both authorized and signed-out requests at the edge. Keep a single active ACME writer and avoid restarting unrelated projects to apply a route change.
