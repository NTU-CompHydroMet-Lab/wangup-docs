# 服務備份與還原 { #service-backups-and-recovery }

對照 [NAS 匯出目錄](../../services/nas/nas-webui.md#nfs-exports)和下表確認備份範圍。**請到目的端核對最近一次完成的快照。** 排程有執行或本機有快照，都不足以確認備份已複製到另一台機器。

| VM | VM 內的計時器 | 臺北時間 | 完成標籤 | NAS 目的目錄 |
| --- | --- | --- | --- | --- |
| Infra 101 | `wangup-backup.timer` | 每天 03:00 | `core-daily` | `/volume2/wangsystem` |
| Data 102 | `wangup-backup.timer` | 每週日 05:00 | `influx-daily` | `/volume2/sensors` |

**PVE 整機備份**涵蓋 101、102、103、110。每週五 22:00 執行 `wangup-weekly`，寫入 `pve-backup`，每台保留最近兩份。到 PVE 核對工作結果、映像時間及包含的磁碟。VM 外掛的 NAS 資料須另行備份。

**Services 103 只做整機備份。** 如需更密集的復原點或資料庫匯出，由各服務負責人安排。還原舊映像後，先確認 `wangresearch-backup.timer` 已停用。以下 Restic 步驟適用於 101、102。

## 核對備份 { #verify-a-backup }

1. 在負責的 VM 上查看 `systemctl list-timers --all` 及計時器對應的服務。查閱 `journalctl -u UNIT.service` 時，將 `UNIT` 換成計時器去掉副檔名後的名稱。
2. 備份程式只在執行期間，於獨立的掛載命名空間掛載 NAS。請在該命名空間內確認來源，或另用唯讀掛載檢查。平時在 VM 看不到備份掛載點是正常現象。
3. 在獲授權的備份環境執行 `restic snapshots --latest 1`，核對主機、路徑、標籤和時間。排除尚未完成的標籤。Data 需有 `influx-daily` 和 InfluxDB 匯出檔，`config-cutover` 只包含 Compose 檔。
4. 排定備份儲存庫完整性檢查與抽樣還原。計時器執行成功無法證明快照內容完整且可還原。

## 還原演練 { #restore-drill }

將還原憑證保存在儲存庫以外。指定快照，用 `restic ls SNAPSHOT_ID` 確認路徑。挑選具代表性的小檔案，還原到空白且限制存取的目錄，再用對應的應用程式驗證。還原資料應比照正式環境保護。

還原身分服務時，一起核對 LDAP 資料與設定、Authelia 資料庫及加密金鑰、Portal 身分對應。確認 Portal 已啟用匯出，指定快照含有 `sqlite/wangup-portal/portal.sqlite3`。Portal 的資料卷與 Compose 專案目錄分開。匯出檔保留會員對應、公告與事件，排除登入工作階段及待確認的帳號異動。

依清單核對 InfluxDB 匯出檔。研究服務需逐一驗證 PgSTAC 資料庫和目錄中引用的資料集路徑。切換流量前，先核對快照後的異動。還原期間避免重複執行工作或發送通知。

在私有維運紀錄留下快照 ID、範圍、還原目的地、驗收結果和所需時間。部分還原請參考 [Restic 還原指南](https://restic.readthedocs.io/en/stable/050_restore.html)。
