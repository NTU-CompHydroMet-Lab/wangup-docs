# PVE 與跳板機 { #pve-and-bastion }

## PVE 網路設定 { #pve-networking }

Beast 連往 PVE `nic0` 的交換器連接埠使用 **原生 VLAN 30** 與 **帶標籤的 VLAN 40**。PVE 的管理位址為 `10.67.30.10/24`，設在 `vmbr0`，閘道為 `10.67.30.1`。

| 網路 | 網段 | PVE 設定 | 虛擬機或設備 |
| --- | --- | --- | --- |
| Compute | `10.67.20.0/24` | 計算主機與 NAS 直接接到 Beast | 閘道 `10.67.20.1` |
| Infrastructure | `10.67.30.0/24` | 101、102、103 連到 `vmbr0`，不加 VLAN 標籤 | `ens18` → `10.67.30.1` |
| JumpBastion | `10.67.40.0/24` | 110 連到 `vmbr0`，標籤為 `40` | `eth0` → `10.67.40.1` |

VM 110 的 VLAN 標籤由 PVE 處理，虛擬機內的網卡不加標籤。若 110 拿到 VLAN 30 的位址，請檢查 **Hardware → Network Device → VLAN Tag** 與 Beast 的連接埠設定。DHCP 只會在收到請求的網段內分配保留位址。

### 計算主機 VM 演練 { #compute-vm-rehearsal }

Compute 使用 VLAN 20。新增測試 VM 前，先檢查 Beast 連往 PVE 的連接埠與沿途的 Trunk。保留原生 VLAN 30 和帶標籤的 VLAN 40。若已允許 VLAN 20 通過就維持原設定，否則經核准後只加 VLAN 20。修改前記下原設定並確認能從主控台登入。

替測試 VM 設定獨立的 MAC 位址與 DHCP 保留位址。虛擬網卡接到 `vmbr0` 並設標籤 20，VM 內不加標籤。PVE 目前以傳統 Linux bridge 方式處理 VM 110 的標籤，演練期間請維持原橋接模式。若 VM 取得管理網段的位址，或未取得位址，先停止演練。啟動應用程式前先確認 Compute 閘道、DNS、PVE 管理介面及跳板機。LDAP、儲存空間、SSH 轉送及網站發布都要另外授權。


在 PVE 執行 `qm config 110`，應會在 `net0` 看到 `bridge=vmbr0,tag=40`。在 110 執行 `ip route get 10.67.30.62`，應經由 `10.67.40.1` 送出，來源位址為 `10.67.40.110`。

??? example "截圖待補 · PVE 網卡與 Beast 連接埠"
    ![PVE 網卡與 Beast 連接埠（示意圖）](../../../illustrations/screenshot-placeholder.svg)

    並列 **VM 110 → Hardware → Network Device** 的 vmbr0、標籤 40，以及 Beast 連接埠的原生 VLAN 30 和帶標籤的 VLAN 40。遮住硬體識別碼。

## 跳板機 { #bastion }

| 路徑 | 預期行為 |
| --- | --- |
| 成員 → `ssh.lab.wangup.org:2222` | Beast 將 TCP 2222 轉送到 `10.67.40.110:2222`。研究室內部的 DNS 會直接解析到 110。 |
| 管理 VPN → `10.67.40.110:22` | 由獨立的管理用 SSH 服務處理，未對外轉送。 |
| 110 → Infra | SSSD 透過 LDAPS 向 `ldap.lab.wangup.org:636` 讀取公鑰。DNS 由 `10.67.40.1` 提供。 |
| 110 → [四台計算主機的位址](../../admin/infrastructure/dns.md#compute-and-bastion) | 可轉送至這些 IP 的任意 TCP 連接埠。跳板機不提供互動式 Shell。 |

110 上的 `wangup-members.service` 讀取 `/etc/ssh/sshd_config.members`。原始設定檔位於 `wangup-ansible` 專案的 `bastion/`。成員使用的 SSH 服務與管理用 SSH 設定分開維護。

| 問題 | 檢查項目 |
| --- | --- |
| 在跳板機驗證失敗 | `systemctl status wangup-members.service`、SSSD、LDAPS 及成員登記的公鑰 |
| 出現 administratively prohibited | 核對 `HostName` 填寫的 IP 與 `PermitOpen`。計算主機更換位址時須同步更新 Beast、110 的 UFW 與 `PermitOpen`。 |
| 轉送逾時 | 在目的主機執行 `ip route get 10.67.40.110`。回程應走 Compute 閘道，並以該主機的保留位址作為來源。 |
| 能連主機，無法連容器 | 在計算主機上比對 `podman port NAME 22/tcp` 和 SSH 別名的設定，並檢查映像檔內的 SSH 服務。 |

目的主機看到的來源是 `10.67.40.110`。請在計算主機上限制 [exporter](../../services/monitoring.md#compute) 和私人工具的存取範圍。連得上 22 埠後，仍須另測容器對外開放的連接埠。
