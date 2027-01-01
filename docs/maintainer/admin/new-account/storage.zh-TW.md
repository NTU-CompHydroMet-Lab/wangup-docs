# 研究室帳號的 NAS 權限 { #nas-access-for-a-lab-account }

確認兩台 NAS 都能查到 LDAP 使用者和 `team` 群組。將 UID 和 GID 數值與計算主機上 `id YOUR_UID` 的結果比對。[NFS 用戶端存取](../../services/nas/nas-webui.md#nfs-exports)和成員權限須分開檢查。

## 分配權限 { #assign-permissions }

| 設備 | 成員權限 |
| --- | --- |
| [Home NAS](https://lab.wangup.org/services/nas/home) · DS1823xs+ | 請成員開啟一次 **File Station → home**。`/volume2/homes` 下自己的資料夾須保留寫入權限。其他成員的分享資料夾按核准範圍開放。 |
| [Data NAS](https://lab.wangup.org/services/nas/data) · DS923+ | 授予 `/volume1/Data` 讀取權限。`/volume1/homes` 維持停用。 |
| 專案匯出目錄 | 與計畫負責人確認群組和讀寫規則。 |

SSH 登入容器後可能遺失附加群組。若主機讀得到核准的路徑，容器卻無法讀取，先比對兩邊的 UID、群組和掛載點。[研究室 Compose 範例](../../../user-guide/containers/lab-images.md#recommended-compose-file)使用 `keep-id` 和 `keep-groups`。

若群組權限不足，到 **Control Panel → Domain/LDAP → LDAP user** 編輯成員，選 **Permissions**。即使群組已有讀取權限，也要核對個別使用者的設定。

- 在 **DS1823xs+** 上，若核准的分享有需要，可對個別成員授予 `homes` 的 **Read only** 權限。核對指定共用資料夾的 ACL，保留本人 `home` 的寫入權限，並確認無法存取無關的私人資料夾。
- 在 **DS923+** 上，必要時將個別使用者的 `Data` 設為 **Read only**。請勿重新啟用已停用的 `homes`。

## 用成員帳號驗收 { #check-from-the-members-session }

在計算主機與成員容器內各執行一次。

```bash
id
stat -c '%u:%g %A %n' "/home/NAS/house/$USER-$(id -u)" /home/NAS/data
findmnt -T "/home/NAS/house/$USER-$(id -u)" -o SOURCE,TARGET,FSTYPE,OPTIONS
findmnt -T /home/NAS/data -o SOURCE,TARGET,FSTYPE,OPTIONS
```

確認成員能在自己的工作目錄儲存檔案，也能讀取核准共用目錄中已知的檔案。確認資料集是唯讀掛載。若掛載點不存在，先檢查[主機部署設定](../new-node/new-node.md#storage-and-containers)，再考慮調整 DSM 權限。
