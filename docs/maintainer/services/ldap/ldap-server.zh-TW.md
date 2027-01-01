# 身分驗證與 Portal { #identity-and-portal }

Infra 101 在 `ldap`、`authelia` 及 `wangup-portal` 三個 Compose 專案中提供身分驗證與帳號服務，專案位於 `/home/user/docker/`。OpenLDAP 保存成員的 Linux 帳號與 SSH 公鑰，Authelia 負責密碼與多因素驗證（MFA）。Portal 儲存兩者的身分對應。

| 介面 | WangUp 設定 |
| --- | --- |
| LDAP | `ldaps://ldap.lab.wangup.org:636` · 搜尋基底 `dc=wangup` |
| OIDC 簽發者 | [auth.lab.wangup.org](https://auth.lab.wangup.org/) · [探索文件](https://auth.lab.wangup.org/.well-known/openid-configuration) |
| Portal | [lab.wangup.org](https://lab.wangup.org/) · 回呼路徑 `/oidc/callback` · 授權範圍 `openid profile` |
| 成員資格 | 有效的 POSIX 帳號、`team` 群組成員資格與 MFA。詳見[新增帳號檢查清單](../../admin/new-account/new-account.md)。 |

## Portal 存取權限 { #portal-access }

| 問題 | 修改 LDAP 前先檢查 |
| --- | --- |
| Authelia 登入成功，Portal 仍拒絕存取 | UserInfo 與通過驗證的 ID Token 必須指向同一個使用者。`preferred_username` 必須恰好對應一筆符合資格的 LDAP 紀錄。 |
| 帳號重建後無法登入 | 比對原先儲存的 issuer、subject 與 LDAP `entryUUID`。沿用帳號名稱不會繼承舊的身分對應。處理衝突前先確認帳號歸屬。 |
| 個人資料只能檢視 | 檢查寫入模式、`admins` 群組、受保護帳號清單及資料版本。受保護的帳號無法自行修改資料。 |
| 只有電子郵件無法修改 | 檢查 SMTP 模式，以及 LDAP 是否有多筆 `mail`。重新寄送後，舊驗證碼即失效。 |
| 只有 SSH 公鑰無法修改 | 檢查 `ldapPublicKey` 物件類別。110 和目的主機上的 SSSD 都必須能讀取已登記的公鑰。 |
| 確認變更後寫入失敗 | 檢查稽核結果和目前的紀錄。登入身分或 `entryCSN` 改變時，原有的確認流程就會失效。 |

新成員請依照[首次設定密碼的流程](../../admin/new-account/new-account.md#first-password)操作。首次成功登入時，Portal 會自動建立身分對應。變更敏感資料時，同一位成員須重新驗證。寫入服務只會更新該成員對應紀錄中的 `mail` 或 `sshPublicKey`。密碼由 Authelia 處理。

## Portal 公告 { #portal-notices }

LDAP `admins` 群組成員可在 **Home → New notice** 發布一般公告、指定維護時段（台北時間），或選擇 **Emergency** 在常用連結上方顯示緊急通知。三種公告都會立即顯示，維護公告在時段結束後從首頁移除。

使用 **Edit → Withdraw** 從首頁撤下公告並保留紀錄。這項操作不會寄信或傳送 Discord 訊息。[監控告警](../monitoring.md)另行處理。

`app_notice` 資料表與 Portal 共用 `wangup-portal_state` 資料卷中的 SQLite 資料庫。除了網頁映像檔，也要獨立驗證 [Portal 匯出檔](../../admin/infrastructure/docker-backup.md#restore-drill)。

??? example "截圖待補 · 維護公告"
    ![維護公告（示意圖）](../../../illustrations/screenshot-placeholder.svg)

    用本機範例公告顯示 Type 選單和兩個台北時間欄位。請勿對成員發布測試公告。

## 上線檢查 { #release-checks }

- 連上 VPN 後，在私有專案 `wangup-portal` 中執行 `bash deploy/check-edge.sh`，檢查 TLS、OIDC 探索文件、授權請求與回呼規則。再實際登入一次。
- Portal 網頁服務同時使用 `compose.yaml`、`compose.write.yaml` 與 `compose.smtp.yaml`。只用基本設定檔啟動，可能缺少寫入或郵件設定。
- 升級 Authelia 時，確認 WangUp 登入頁主題、第一台裝置註冊與重新驗證功能。後端和介面須採用相符的上游版本。
- [復原](../../admin/infrastructure/docker-backup.md#restore-drill)時須使用時間點相容的 LDAP 目錄、Authelia 狀態與 Portal 身分資料庫。

## 發布手冊 { #publishing-the-handbook }

GitHub Pages 從 `wangup-docs` 建置中英文兩個版本。Infra 101 每五分鐘檢查一次更新。Portal 在 `/docs/` 提供英文版，在 `/docs/zh-TW/` 提供繁體中文版。驗收與回復舊版的流程請見 `wangup-portal` 的 `deploy/HANDBOOK.md`。修改 `handbook/build.py` 的雜湊值前，先審查產生的 HTML、靜態資源與搜尋索引。

確認未登入時，開啟文章與搜尋索引都會導向 `/login`。登入後測試搜尋、文章直連與 **← Portal**。兩個版本都不可發布機密或個人資料。
