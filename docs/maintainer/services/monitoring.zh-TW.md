# 監控 { #monitoring }

在 [Grafana](https://grafana.lab.wangup.org/) 查看趨勢。Infra 101 的 Compose 專案位於 `/home/user/docker/monitoring/`。Prometheus 讀取 `prometheus/prometheus.yml`。除了監控目標的健康狀態，也要檢查實際收到的資料。

| 在 101 上查詢 | 檢查項目 |
| --- | --- |
| `http://127.0.0.1:9090/api/v1/targets` | 工作名稱、擷取網址、健康狀態與上次擷取錯誤 |
| `http://127.0.0.1:3000/api/health` | Grafana 資料庫狀態 |
| `http://10.67.30.62:9099/metrics` | Harbor exporter |
| `http://10.67.30.102:8086/metrics` | InfluxDB exporter。另查[感測器最新資料時間](influx/influx.md#missing-data)。 |

## 計算主機 { #compute }

| Prometheus 工作 | TCP 連接埠 | 主機 |
| --- | --- | --- |
| `node` | 9100 | 全部四台 |
| `fail2ban` | 9191 | 全部四台 |
| `cadvisor` | 9280 | 全部四台 |
| `smartctl` | 9633 | 全部四台 |
| `nut` | 9199 | 3090、4090、Ripper |
| `gpu` | 9835 | 3080、3090、4090 |

核對[計算主機的保留 IP](../admin/infrastructure/dns.md#compute-and-bastion)、`/etc/containers/systemd/` 的監聽位址及 Prometheus 監控目標。在各台主機上限制只有 `10.67.30.62` 能存取 exporter。[成員跳板機](../hardwares/network/network.md#bastion)可轉送至任意 TCP 連接埠，因此除了 Beast，也要檢查主機本身的規則。

??? example "截圖待補 · Prometheus 監控目標"
    ![Prometheus 監控目標（示意圖）](../../illustrations/screenshot-placeholder.svg)

    顯示一台計算主機的工作名稱、健康狀態及上次擷取時間。裁掉無關位址與所有告警註解。

## NAS { #nas }

`nas-fast` 和 `nas-slow` 都會透過 UDP 161 的 SNMP 輪詢[兩台 NAS](nas/nas-webui.md)，共須檢查四個監控目標。`synology-quota` 工作另用獨立的 exporter 呼叫 DSM HTTPS API。若 SNMP 正常但配額面板空白，請檢查 DSM 的 TLS 憑證名稱、權限及傳回的使用者資料。

維運告警由 Alertmanager 處理。Portal 公告由人員手動發布，無法從有無公告判斷服務是否正常。
