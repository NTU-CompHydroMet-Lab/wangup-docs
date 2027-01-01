# 感測器與 RainGauge { #sensors-and-raingauge }

USB 儀器接在 **Ripper**。資料收集程式經由 Infra 101 寫入 `https://influxdb.lab.wangup.org`。資料庫與 RainGauge API 在 Data 102 上執行，收集程式無須直連 102。

| 對外主機名稱 | 從 101 連入的後端位址 | 正常回應 |
| --- | --- | --- |
| `influxdb.lab.wangup.org` | `http://10.67.30.102:8086/health` | `status: pass` |
| `raingauge.lab.wangup.org` | `http://10.67.30.102:8001/healthz` | `status: ok` |

在 102 上，Docker 將連接埠綁定到 `10.67.30.102`。`/etc/wangup-data.nft` 的 DNAT 前置規則允許來源 `10.67.30.62` 從 `ens18` 連入。從筆電直連會逾時，這是預期行為。

## 資料缺漏 { #missing-data }

1. 從 101 核對上述兩個健康檢查與 [Traefik 路由](../traefik/traefik.md#route-sources)。若是 Parsivel，請比對 RainGauge 的 `/parsivel/status` 與 InfluxDB 最新一筆資料。
2. 若沒有新資料，請檢查 Ripper 上對應的收集程式。即使感測器離線，API 仍可能正常顯示歷史圖表。
3. 若有新資料，請核對 Grafana 或 API 的查詢時間範圍、時區與資料來源。Wangbot 使用內部 RainGauge 位址 `http://10.67.30.102:8001`。同時只執行一個 Wangbot。

## USB 資料收集程式 { #usb-collectors }

| 儀器 | Ripper 上的服務 |
| --- | --- |
| 傾斗式雨量計 | `wangup-tbrg.service` |
| 風速風向計 | `wangup-wind.service` |
| WS100 | `wangup-ws100.service` |
| Parsivel | `wangup-parsivel.service` |
| Pluvio | `wangup-pluvio.service` |

請比對 `/dev/serial/by-id/` 與 `inventory/group_vars/collectors.yml` 的 `collector_adapters` 設定。Quadlet 設定檔放在 `/etc/containers/systemd/`。重新開機後，USB 連接埠編號可能改變。每台儀器只保留一個寫入程式，維護後記得確認資料時間戳記有更新。
