# 帳號申請、異動與停用 { #account-lifecycle }

向新成員收集**想使用的帳號名稱**和**學校信箱**，建立前與本人或引介人核對。首次設定密碼及登記驗證裝置，都需要能收取該信箱的郵件。

## 新增使用者 { #adding-new-users }

1. 在 LDAP Account Manager 的 `ou=people,dc=wangup` 下建立 POSIX 帳號。確認帳號名稱與 UID 數字在目錄及 NAS 都未使用。主要 GID、家目錄和登入 Shell 依一般成員的設定填寫。`mail` 欄位只填一個已核對的信箱。
2. 在 **Unix → Edit groups** 明確把帳號加入 `team`（`memberUid`）。Portal 能辨識主要群組，Authelia 的密碼 ACL 則會檢查成員清單。依核准的主機加入 `ssh-up3080`、`ssh-up3090`、`ssh-up4090` 或 `ssh-ripper`，專案群組另行授權。
3. 在 **SSH public key** 加入 `ldapPublicKey` 擴充類別，金鑰留空讓成員自行上傳。設定[初始密碼](#first-password)並儲存帳號後，確認物件類別已加入。
4. 核對 [Podman ID 範圍](#podman-ids)、[NAS 權限](storage.md)、[VPN 授權](#member-vpn)與 [GitHub 組織](#github-membership)。各計畫需要的 Harbor 或資料存取權限另與負責人確認。
5. 將帳號名稱和下方兩個公開連結交給新成員。新成員還無法開啟 Portal 文件時，帶領他的學長姐也可以先轉交。

### 首次設定密碼 { #first-password }

建立帳號時，為每人產生一組獨立的隨機密碼。設定後即丟棄，不必傳給成員。帳號保持啟用，讓成員能走正常的密碼重設流程。

> 你的 WangUp 帳號已建立。請在[設定密碼](https://auth.lab.wangup.org/reset-password/step1)頁面輸入帳號名稱，再開啟學校信箱收到的連結。接著登入 [WangUp Portal](https://lab.wangup.org/)，跟著畫面提示登記第一台驗證裝置。以上步驟都不需要 VPN。

Authelia 將重設連結寄到目錄登記的信箱。若未收到信，請核對信箱、使用者查詢結果與 Authelia 通知設定。申請頁面顯示成功不代表郵件已送達。能開連結卻無法儲存時，請核對 `team` 的成員清單與密碼 ACL。受保護帳號、`admins` 成員及主要 GID 為 `10048` 的帳號不適用網頁密碼重設。

### Podman 的附屬 UID 與 GID { #podman-ids }

Rootless Podman 需要各一段附屬 UID 和 GID。四台計算主機都使用 `subid: sss`。請用新帳號名稱在 **up3080、up3090、up4090 和 ripper** 查詢目錄分配的範圍。

```bash
id YOUR_UID
getsubids YOUR_UID
getsubids -g YOUR_UID
```

研究室的兩組範圍都用 `start = uidNumber × 65536`、`count = 65536`。比對四台主機的起始值和數量。分配新範圍前，請到分配來源確認沒有重疊。

| 查詢結果 | 處理方式 |
| --- | --- |
| 每台主機的兩組範圍都正確 | 繼續測試成員容器，無須新增本機紀錄。 |
| 每台主機兩項查詢都無結果 | 啟動 Podman 前，先查該帳號在目錄中的 subID 分配。能登入 SSH 不代表能啟動容器。 |
| 主機結果不一致，或只有一組範圍 | 以[運作正常的計算主機](../new-node/new-node.md#directory-and-ssh)為準，比對 `subid: sss`、SSSD 的 subID provider 和帳號紀錄。已有容器資料的帳號須保留原對應。 |

??? note "舊版本機分配腳本"
    Ripper 上的 `/home/wangsys/scripts/update_subids.sh` 會先將 `/etc/subuid` 和 `/etc/subgid` 備份成同目錄的 `.bak` 檔，再列舉 UID 為 10000 到 59999 的使用者。若 `/etc/subuid` 中缺少該帳號，腳本會附加兩組範圍。它不會更新目錄服務、檢查範圍重疊或單獨修復缺漏的 GID 紀錄。在採用本機檔案的主機使用前，請先核對上述條件。

### UniFi Fabric { #member-vpn }

在 `wangup` 工作區，將已確認的學校信箱加入 **Dream Machine Beast** 站台，套用成員政策並授予 **One-Click VPN** 權限。站台指派和 LDAP 帳號須分開確認。

請成員在 UniFi Endpoint 輸入 `wangup`，用學校信箱和研究室密碼登入。確認看得到 One-Click VPN，連線後開啟[兩台 DSM 的連結](../../../user-guide/storage/synology.md)。若又出現 VPN 提示，請檢查 [DNS 和路由](../infrastructure/dns.md#entry-points)。若能進入 DSM 卻找不到資料夾，請檢查 [NAS 帳號](storage.md)。

### GitHub 組織 { #github-membership }

1. 請新成員提供 GitHub 使用者名稱，核對個人頁面。研究室帳號和 GitHub 帳號可以不同。
2. 由組織擁有者到 [NTU-CompHydroMet-Lab → People](https://github.com/orgs/NTU-CompHydroMet-Lab/people)，選 **Invite member**，以 GitHub 使用者名稱邀請，角色選 **Member**。依計畫需求加入對應的 Team。
3. 請成員登入受邀帳號接受邀請。若邀請逾期，核對帳號後重新寄送。[GitHub 邀請說明](https://docs.github.com/en/organizations/managing-membership-in-your-organization/inviting-users-to-join-your-organization)

在 Portal 連結 GitHub 帳號不會自動加入組織。

## Portal 身分綁定 { #portal-identity }

第一次成功登入時，Portal 會自動將通過驗證的 OIDC issuer 和 subject 綁定至 LDAP 的 `entryUUID`，不需另行註冊。[登入與編輯問題排查](../../services/ldap/ldap-server.md#portal-access)

結案前，請新成員用自己的帳號逐項確認。

| 檢查項目 | 預期結果 |
| --- | --- |
| [帳號](https://lab.wangup.org/account) | 成員能設定密碼、登記裝置、看到自己的帳號與群組，並能使用信箱和 SSH 金鑰管理功能。 |
| [GitHub](#github-membership) | 在 People 中確認已是組織成員。若有專案權限，請本人開啟指定的私有 repo。 |
| [VPN 與 DSM](#member-vpn) | 連上 One-Click VPN，登入兩台 DSM，在 Home NAS 開啟 **File Station → home**。 |
| [SSH](../../../user-guide/onboard/access.md#ssh) | 成員上傳公鑰後，能透過[跳板機](../../hardwares/network/network.md#bastion)建立新連線，登入獲授權的主機。 |
| [儲存空間](storage.md) | 成員能開啟並寫入個人資料夾，也能從主機及容器讀取獲授權的資料集。 |
| [開發環境](../../../user-guide/onboard/development.md#containers) | 成員能下載獲授權的映像檔，並在目標主機啟動 rootless 容器。 |

## 帳號復原與離開研究室 { #recovery-and-departure }

更換無法使用的信箱或重設遺失的驗證裝置前，請透過其他管道確認本人身分。若私鑰遺失，請在所有使用該金鑰的帳號撤銷對應公鑰，並檢查帳號活動。Portal 移除金鑰只會影響目前登入的帳號。

新的 SSH 連線若屬於 `guests` 或 `graduate`，即使同時有[跳板機](../infrastructure/dns.md)的 `team` 或計算主機的 `ssh-<host>` 權限，仍會遭拒。主機政策也會影響使用 PAM 的排程工作。既有連線和通道須另行檢查。

研究室映像檔 `library/devel` 0.12 與 `kilin/devel` 0.21 會在每次 SSH 連線時核對容器擁有者及 `ssh-<host>` 群組。`guests` 和 `graduate` 的拒絕規則優先。OpenSSH 透過 NSS 取得群組，並可透過 SSSD 查詢公鑰。若容器和主機的存取結果不同，請在容器內檢查 `/run/host-hostname` 和 `sshd -T`。

群組異動在快取更新後生效。請逐台檢查既有連線和對外開放的連接埠。舊版及自行管理的容器可能使用其他 SSH 規則。

封存帳號時，加入 `graduate` 並移出 `team`、各主機的 `ssh-<host>` 和 `publishers`。確認主要群組沒有保留相關權限。保留 UID、個人群組和檔案。復用時先核對身分和信箱，再依目前需要恢復權限。

成員離開時，移除主機群組、停用目錄及 Portal 存取、撤銷登入工作階段與 UniFi 站台和 VPN 權限。另行核對 GitHub 組織與 Team、NAS 個別權限及服務權杖。檢查各主機的本機金鑰、執行中工作、容器與排程。重新分配 ID 或移除資料之前，先移轉要保留的檔案擁有權。快取更新後，以新連線確認停權生效。

??? example "待補截圖 · LDAP Account Manager"
    ![LDAP Account Manager（示意圖）](../../../illustrations/screenshot-placeholder.svg)

    用虛構帳號示範 team 群組成員和 SSH 公鑰擴充類別。遮蔽真實目錄紀錄、位址與金鑰。

??? note "LDAP Account Manager 與 DSM 畫面（已過時）"
    以本頁的群組、家目錄和存取規則為準。畫面名稱與預設值可能隨安裝版本不同。

    ![使用者清單（已過時）](pla-admin-users.png){ loading=lazy }
    ![編輯群組（已過時）](pla-admin-edit-group.png){ loading=lazy }
    ![新增 SSH 擴充功能（已過時）](pla-add-ssh-ext.png){ loading=lazy }
    ![DSM 權限（已過時）](nas-setting-permission.png){ loading=lazy }
