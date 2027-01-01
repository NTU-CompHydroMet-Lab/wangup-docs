# 常用資訊速查 { #quick-reference }

先設定[透過跳板機連線的 SSH 別名](onboard/access.md#ssh)，之後在終端機和 VS Code 都能用同一個主機名稱。

## 計算主機 { #servers }

| 連線指令 | 硬體 |
| --- | --- |
| `ssh up3080` | RTX 3080, 10 GB |
| `ssh up3090` | RTX 3090 Ti, 24 GB |
| `ssh up4090` | RTX 4090, 24 GB |
| `ssh ripper` | Threadripper，僅 CPU |

[CPU、記憶體與網路架構](../infrastructures/computing-specs.md) · [共用資源使用原則](rules-of-conduct.md)

## 儲存路徑 { #storage-paths }

| 計算主機上的路徑 | 用途 |
| --- | --- |
| `/home/NAS/house/$USER-$(id -u)` | 跨主機共用的個人專案和成果 |
| `/home/NAS/data` | 共用資料集，唯讀 |
| `$HOME` | 各主機的工具、快取和暫存檔 |

從筆電[上傳專案](storage/transfer.md)。

```bash
nas=$(ssh up3080 'cd "/home/NAS/house/$USER-$(id -u)" && pwd -P')
rsync -avP ./project/ "up3080:${nas:?}/project/"
```

## 研究室映像檔 { #lab-images }

[開發範例](onboard/development.md)在 3080 上執行 `dev` 服務。除非另有註明，下列指令都在 `up3080` 執行。

| 用途 | 指令 |
| --- | --- |
| 登入 Harbor | `podman login registry.lab.wangup.org` |
| 啟動開發環境 | `podman compose up -d` |
| 從筆電連線 | `ssh -p 12345 up3080`，請替換成自己設定的連接埠和主機 |
| 查看狀態與紀錄 | `podman compose ps`、`podman compose logs dev` |
| 在容器內依鎖定檔安裝套件 | `uv sync --frozen` |
| 保留主機上的互動工作階段 | 用 `tmux new -s work` 建立，再用 `tmux attach -t work` 接回 |

## 服務入口 { #services }

- [發布網站](containers/publish.md)，申請研究室網址並選擇是否使用 Portal 登入。
- 在 [Portal](https://lab.wangup.org/account) 管理信箱、SSH 金鑰、密碼與雙因素驗證，不需要 VPN。
- [Home NAS](https://lab.wangup.org/services/nas/home) 放個人專案，[Data NAS](https://lab.wangup.org/services/nas/data) 放共用資料集。兩者的網頁介面都需要 [UniFi VPN](onboard/access.md#vpn)。
- 在 [Services](https://lab.wangup.org/services) 找到研究室聊天室、官網和 [Zotero 同步網址](storage/synology.md#zotero)。
- [Harbor](https://registry.lab.wangup.org/) 存放映像檔，[Grafana](https://grafana.lab.wangup.org/) 提供監控儀表板，[GitHub](https://github.com/NTU-CompHydroMet-Lab) 存放專案原始碼。
