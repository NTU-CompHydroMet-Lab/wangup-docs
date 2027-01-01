# Traefik 與研究服務 { #traefik-and-research-services }

Beast 將 HTTPS 連線轉送至 **Infra 101**。Traefik 依主機名稱與路徑選擇路由。測試時請使用[服務主機名稱](../../admin/infrastructure/dns.md#entry-points)。即使網站正常，直接用 IP 連線也可能收到預設的 404 回應。

## 路由設定來源 { #route-sources }

先到 101 的 `/home/user/docker/traefik/` 查看設定。

| 檔案或來源 | 用途 |
| --- | --- |
| `traefik.yml` | 連線入口、設定來源與憑證解析器 |
| `dynamic/sensors.yml` | 102 的 [InfluxDB 與 RainGauge](../influx/influx.md) |
| `dynamic/research.yml` | 103 上各組 STAC API 與瀏覽介面 |
| `dynamic/portal.yml` | 對外 HTTPS 入口 `lab.wangup.org` → `wangup-portal-web:8000`。Portal 要求透過 OIDC 登入。 |
| `dynamic/zotero.yml` | [Zotero 同步](../../../user-guide/storage/synology.md#zotero) → `https://wangup26.synology.me:5006`。僅處理 `/home/zotero/` 及該目錄正下方的檔案。 |
| Docker 標籤 | 與各個 Compose 專案一併定義的路由 |

Portal 的 `/services/nas/home` 與 `/services/nas/data` 都要求成員登入。Traefik 會清除傳入的 `X-WangUp-VPN` 標頭。僅限這兩條路徑，若連線來自 [UniFi VPN 網段](../../admin/infrastructure/dns.md#entry-points)，Traefik 會將標頭設為 `1`。Portal 會將瀏覽器導向固定的 DSM 網址，或顯示 VPN 連線說明。DSM 仍有獨立的防火牆與帳號權限。重建 VPN 時，請核對 `portal.yml` 中的網段、兩筆 DNS 解析結果、兩條路由，以及未連 VPN 時的提示。

TLS 失敗時請檢查憑證名稱與 [DNS 驗證](../../cloud/cloudflare/cloudflare.md)。收到 404 時檢查路由規則。收到 502 或 504 時，請**從 101** 測試後端。受保護的路由可能會正常導向 Authelia。

## 研究服務 { #research-services }

後端位址為 `10.67.30.103`。下列名稱均位於 `lab.wangup.org` 之下。

| 名稱 | API／瀏覽介面連接埠 | 專案 | 存取方式 |
| --- | --- | --- | --- |
| `cwa-stac` | 8105 / 8106 | `cwa-stac-db` | Authelia |
| `lab-stac` | 8115 / 8116 | `lab-stac` | Authelia |
| `pycon-stac` | 8125 / 8126 | `pycon-stac` | 公開 |
| `stac` | 8135 / 8136 | `stac-container-pipeline` | 已停用靜態檔案下載。能開啟瀏覽介面仍不代表能取得資料。 |

在 API 連接埠檢查 `/stac/collections`，並在配對的瀏覽介面連接埠檢查 `/`。授權功能的概念驗證服務僅限本機迴路存取。靜態檔案伺服器可能連同目錄的中繼資料一起公開實際資料，請維持停用，並保持已退役的 [NFS 共用目錄](../nas/nas-webui.md#nfs-exports)關閉。

## 變更路由 { #route-changes }

一併核對主機名稱、上游服務、驗證中介軟體與來源限制。在對外入口分別測試已授權及未登入的請求。同一時間只能有一個服務寫入 ACME 資料，套用路由變更時請避免重啟無關專案。
