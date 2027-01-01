# 新增計算主機 { #provision-a-compute-host }

## 網路與管理 { #network-and-management }

在 Beast 登記主機網卡，分配 Compute 網段位址、DNS 名稱與閘道。調整路由時保留主控台連線。核對使用中的網卡名稱、MAC 位址和預設路由。檢查回到 VPN 用戶端和跳板機的路徑。主機有多張網卡時，分別測試各個獲准來源。

```bash
ip -br address
ip route
ip route get 10.67.40.110
getent ahostsv4 ldap.lab.wangup.org registry.lab.wangup.org
timedatectl status
```

依[服務路由表](../infrastructure/dns.md)核對設定。另行確認 SSH 主機指紋，保留已測試的本機救援帳號。設定目錄服務前，先安裝作業系統更新並確認時間同步。

## 目錄服務與 SSH { #directory-and-ssh }

套用統一管理的 SSSD 和 NSS 設定。保護查詢帳號憑證，驗證 LDAPS 憑證與信任鏈，並套用群組規則。將 SSH 公鑰查詢交給 SSSD。重新載入 SSH 前執行 `sshd -t`。關閉管理連線前，先測試成員能否建立新連線。

```bash
id YOUR_UID
getent passwd YOUR_UID
getsubids YOUR_UID
getsubids -g YOUR_UID
```

比對主機、LDAP 和 NAS 上的 UID 及 GID 數值。確認 `subid: sss`，再與正常主機比對[附屬 ID 範圍](../new-account/new-account.md#podman-ids)。確認本機家目錄和互動式 Shell 正常。一般成員無須管理員權限。

## 儲存空間與容器 { #storage-and-containers }

套用 NFS 掛載或自動掛載設定。用成員帳號開啟路徑並[核對掛載來源與權限](../../../user-guide/storage/overview.md#managing-files)。啟動容器前，確認個人目錄可寫入、共用資料集唯讀。映像檔存放在主機的本機磁碟。

安裝 Podman、Compose provider 和 rootless 執行環境。GPU 主機另須核對 NVIDIA 驅動程式、工具組與 CDI 裝置。檢查 `podman info`，用成員帳號啟動[已知可用的映像檔](../../../user-guide/containers/use-podman.md)並掛載專案。再進容器確認能看到 GPU。

## 驗收 { #acceptance }

重新開機後，測試跳板機 SSH、DNS、從 Harbor 下載映像檔、儲存空間和一項具代表性的工作。限制 exporter 只接受監控來源，並在 Infra 確認收到新資料。啟用成員轉送前先核對監聽中的連接埠。同步更新主機清單、SSH 目的地、防火牆規則和[硬體規格表](../../../infrastructures/computing-specs.md)。
