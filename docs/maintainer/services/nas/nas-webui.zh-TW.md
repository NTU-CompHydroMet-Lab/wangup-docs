# NAS 與 NFS { #nas-and-nfs }

| 設備 | Beast DNS | 位址 | 主要用途 |
| --- | --- | --- | --- |
| DS1823xs+ | `wangup26.synology.me` → `nas1823.lab.wangup.org` | `10.67.20.182` | 個人家目錄與服務備份 |
| DS923+ | `wangup.synology.me` → `nas923.lab.wangup.org` | `10.67.20.139` | 共用資料集 |

連線至 [DSM](../../../user-guide/storage/synology.md) 時，請使用與憑證相符的主機名稱。101 的配額 exporter 會呼叫 `https://wangup26.synology.me:5001/webapi/entry.cgi`。若解析到外部位址，請修正 Beast 的別名設定，並維持 TLS 驗證。

## NFS 共用目錄 { #nfs-exports }

| NAS | 匯出路徑 | 用戶端與用途 |
| --- | --- | --- |
| DS1823xs+ | `/volume2/homes` | 四台計算主機可讀寫。個人路徑為 `/home/NAS/house/$USER-$(id -u)`。 |
| DS1823xs+ | `/volume1/Custom` | 限研究專案使用。除了用戶端網段，也要檢查專案的 DSM 存取控制清單（ACL）。 |
| DS1823xs+ | `/volume2/wangsystem` | Infra 101 · `10.67.30.62` · 備份 |
| DS1823xs+ | `/volume2/sensors` | Data 102 · `10.67.30.102` · 備份 |
| DS1823xs+ | `/volume2/services` | Services 103 · `10.67.30.103` · 保留的舊 Restic 快照 |
| DS1823xs+ | `/volume2/pve-backup` | PVE · 四台 VM 整機備份 |
| DS923+ | `/volume1/Data` | 計算主機及經核准的基礎設施用戶端，以唯讀方式掛載至 `/home/NAS/data` |
| DS923+ | `/volume1/homes` | 已停用，維持不匯出。資料復原需求個別處理。 |

??? example "截圖待補 · DSM 的 NFS 權限"
    ![DSM 的 NFS 權限（示意圖）](../../../illustrations/screenshot-placeholder.svg)

    並列 DS923+ 的 Data 共用資料夾允許的用戶端範圍、唯讀權限及資料夾本身的權限。遮住使用者與群組清單。

## 存取權限檢查 { #access-checks }

計算主機與儲存設備共用 VLAN 20。掛載遭拒時，檢查 NAS 的用戶端規則、來源 IP 和匯出路徑。若能掛載卻無法讀取檔案，請檢查成員的 UID、群組與 [DSM 權限](../../admin/new-account/storage.md)。

基礎設施網段經由 Beast 使用 TCP 2049。請比對 VM 本身的位址與 NFS 匯出規則。此流程無須開放 PVE 主機、跳板機或成員 VPN 存取 NFS。DSM 登入與 NFS 存取權限要分開確認。
