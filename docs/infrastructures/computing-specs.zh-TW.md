# 計算主機與儲存設備規格 { #compute-and-storage-specifications }

## 計算主機 { #compute-servers }

| 主機 | CPU | GPU 與顯示記憶體 | 可用記憶體 |
| --- | --- | --- | --- |
| `up3080` | Intel i7-11700 | RTX 3080, 10 GB | 121 GiB |
| `up3090` | AMD Ryzen 9 5950X | RTX 3090 Ti, 24 GB | 76 GiB |
| `up4090` | Intel i7-12700 | RTX 4090, 24 GB | 123 GiB |
| `ripper` | AMD Threadripper PRO 7965WX | 僅 CPU | 251 GiB |

這些主機由成員共用。開始工作前，先用 `free -h` 和 `nvidia-smi` 確認可用記憶體與 GPU 用量。[設定 SSH 別名](../user-guide/onboard/access.md#ssh)

## 儲存設備 { #storage }

| 設備 | 儲存空間容量 | 計算主機上的路徑 |
| --- | --- | --- |
| DS1823xs+ | 儲存空間 2，111.7 TiB | `/home/NAS/house/$USER-$(id -u)`，個人工作目錄 |
| DS923+ | 儲存空間 1，83.7 TiB | `/home/NAS/data`，唯讀共用資料 |
| 本機磁碟 | 在該主機執行 `df -h "$HOME"` | `$HOME`，各主機獨立 |

表列數字是整個共用儲存空間的容量。個人配額和實際權限請見[儲存空間檢查](../user-guide/storage/overview.md)。

## 網路架構 { #network-topology }

![成員連線方式、研究室服務與共用儲存空間](infra-topo.svg)

四台計算主機的 SSH 連線都經過跳板機。DSM 需要 UniFi VPN，Portal 可直接經公網 HTTPS 開啟。NFS 流量只在計算主機與儲存設備間傳輸。[服務路由](../maintainer/admin/infrastructure/dns.md)
