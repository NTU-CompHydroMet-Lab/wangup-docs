# 儲存空間概覽 { #storage-overview }

## 路徑對照 { #locations }

Home NAS 的個人資料夾以 `username-uid` 命名。請在 **3080** 執行 `echo "/home/NAS/house/$USER-$(id -u)"` 查看實際路徑。筆電上的帳號名稱和 UID 可能不同。

| 計算主機上的路徑 | 儲存位置 | 用途 |
| --- | --- | --- |
| `/home/NAS/house/$USER-$(id -u)` | DS1823xs+ | 跨主機共用的個人專案、模型檢查點與成果 |
| `/home/NAS/data` | DS923+ | 共用資料集，唯讀 |
| `$HOME` | 本機磁碟 | 個人設定、環境、快取與暫存檔 |

專案共用資料夾需要另外申請權限。[NAS 容量](../../infrastructures/computing-specs.md#storage)由研究室成員共用。

## 檔案管理 { #managing-files }

首次使用請先[連上 VPN](../onboard/access.md#vpn) 並[開啟個人資料夾](synology.md#file-station)。之後用 SSH 登入計算主機，就能存取同一批檔案，不需要 VPN。

??? question "如何確認資料夾在 NAS 上？"

    ```bash
    (cd "/home/NAS/house/$USER-$(id -u)" && findmnt -T . -o SOURCE,FSTYPE,OPTIONS)
    (cd /home/NAS/data && findmnt -T . -o SOURCE,FSTYPE,OPTIONS)
    ```

    兩個路徑都應使用 NFS。即使 NAS 限制寫入，用戶端仍可能顯示 `rw`。結果請存入自己的資料夾。若顯示為本機磁碟，請先聯絡維運人員再寫入。

用 `du -sh "/home/NAS/house/$USER-$(id -u)/projects"` 查看專案用量。檔案系統的可用空間和 DSM 分配給你的額度可能不同。

## 存取效能 { #speed }

依序讀取大型檔案時可直接從 NAS 讀取。若需頻繁隨機讀取小檔，先將需要的部分複製到 `$HOME`。套件快取和執行環境請放在本機。

## 資料備份 { #data-safety }

研究室的服務備份不涵蓋個人專案。無法重建的檔案請自行另存一份。

## 隱私與權限 { #privacy }

專案資料夾只開放給合作對象。私鑰與 API 憑證請放在共用資料夾以外。
