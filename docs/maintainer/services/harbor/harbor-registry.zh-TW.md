# Infra 上的 Harbor { #harbor-on-infra }

`registry.lab.wangup.org` 在內網解析為 `10.67.30.62`。請從計算主機檢查 `/v2/`。匿名請求收到 **401** 代表倉庫要求驗證，接著再[用有權限的帳號拉取映像檔](../../../user-guide/services/harbor.md)。

## 重新開機後 { #after-a-reboot }

在 101 上，`wangup-harbor.service` 會啟動 `/home/user/docker/harbor` 內既有的 Compose 專案。這是一次性執行的服務，狀態顯示 **active (exited)** 屬正常現象。請另外檢查各容器的健康狀態。

```bash
systemctl status wangup-harbor.service
cd /home/user/docker/harbor && docker compose -p harbor ps -a
```

| 問題 | 優先檢查 |
| --- | --- |
| 開機後代理伺服器回傳 404 | 檢查 Harbor 的代理服務與 [Traefik 路由](../traefik/traefik.md)。 |
| 多個容器因 syslog 連線失敗而無法啟動 | `harbor-log` 須先在 `127.0.0.1:1514` 接受 TCP 連線，才能啟動其餘容器。請檢查該服務的日誌。 |
| 能開啟網頁，無法拉取映像檔 | 核對倉庫名稱、標籤、digest 與專案成員資格。推送失敗時也要檢查配額。 |

請維持 `tools/wangup-harbor.service` 的啟動順序。先啟動日誌接收服務，等核心服務就緒後再啟動其餘容器。`install.sh` 僅供安裝時使用。[復原](../../admin/infrastructure/docker-backup.md)時請一併保留倉庫資料、資料庫、設定檔與金鑰。
