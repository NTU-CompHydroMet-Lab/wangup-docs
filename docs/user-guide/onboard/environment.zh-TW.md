# 運算環境 { #compute-environment }

四台主機都用同一個研究室帳號[經跳板機連線](access.md#ssh)。**NAS 檔案可跨主機存取，家目錄、容器和執行中的工作各自留在原主機。**

## 檔案放在哪裡 { #where-your-files-live }

| 路徑 | 用途 | 存取範圍 |
| --- | --- | --- |
| `/home/NAS/house/$USER-$(id -u)` | 個人專案、模型檢查點與成果 | 四台主機 |
| `/home/NAS/data` | 共用資料集，唯讀 | 四台主機 |
| `$HOME` | 執行環境、快取和暫存檔 | 僅限本機 |

要接回 `up3080` 上的 [tmux 工作階段](../tools.md#sessions)，請重新連上 3080。若要換主機工作，可在新主機開啟同一份 [NAS 專案](../storage/overview.md#managing-files)，並在當地[啟動容器](development.md#containers)。

## GPU 規格 { #gpus }

| 主機 | GPU | 顯示記憶體 |
| --- | --- | --- |
| `up3080` | RTX 3080 | 10 GB |
| `up3090` | RTX 3090 Ti | 24 GB |
| `up4090` | RTX 4090 | 24 GB |
| `ripper` | 僅 CPU | — |

用 `nvidia-smi` 查看目前用量。執行[長時間工作](../rules-of-conduct.md)前，請先到 [Discord · 哈啦區](https://discord.com/channels/1085232801722421258/1154264028823166976)協調。[各主機的 CPU 與記憶體](../../infrastructures/computing-specs.md#compute-servers)
