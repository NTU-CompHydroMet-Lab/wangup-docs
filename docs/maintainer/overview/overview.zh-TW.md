# 維運總覽 { #maintainer-overview }

請透過**管理 VPN** 操作 [Proxmox VE](https://pve.lab.wangup.org:8006/) 與各台 VM。[成員跳板機](../../user-guide/onboard/access.md#ssh)只轉送到計算主機。

## 基礎設施 { #infrastructure }

| 系統 | 位址 | 相關設定與服務 |
| --- | --- | --- |
| Beast | `10.67.20.1` · `10.67.30.1` · `10.67.40.1` | [DNS、DHCP、VPN 與連接埠轉送](../admin/infrastructure/dns.md) |
| PVE | `10.67.30.10:8006` | [虛擬網卡與 VLAN](../hardwares/network/network.md) |
| Infra 101 | `10.67.30.62` | [Traefik](../services/traefik/traefik.md)、[身分驗證與 Portal](../services/ldap/ldap-server.md)、[Harbor](../services/harbor/harbor-registry.md)、[監控](../services/monitoring.md)與 Wangbot |
| Data 102 | `10.67.30.102` | [InfluxDB 與 RainGauge](../services/influx/influx.md) |
| Services 103 | `10.67.30.103` | [STAC API、瀏覽介面與專案資料庫](../services/traefik/traefik.md#research-services) |
| Bastion 110 | `10.67.40.110` | [成員轉送用 2222 埠，管理用 SSH 走 22 埠](../hardwares/network/network.md#bastion) |
| Ripper | `10.67.20.100` | [USB 資料收集程式](../services/influx/influx.md#usb-collectors)與 CPU 運算 |
| NAS | `10.67.20.182` · `10.67.20.139` | [DSM 別名與 NFS 共用目錄](../services/nas/nas-webui.md) |

## 日常維運 { #operations }

| 問題或工作 | 參考文件 |
| --- | --- |
| 建立、復原或停用帳號 | [帳號管理](../admin/new-account/new-account.md) · [NAS 權限](../admin/new-account/storage.md) |
| 多因素驗證成功，仍無法使用 Portal | [身分對應與寫入權限](../services/ldap/ldap-server.md#portal-access) |
| SSH 能連主機，無法連容器 | [轉送路徑](../hardwares/network/network.md#bastion) · [容器對外的 SSH 連接埠](../../user-guide/onboard/development.md#containers) |
| 重新開機後無法使用映像檔倉庫 | [Harbor 啟動順序](../services/harbor/harbor-registry.md) |
| 儀表板停止更新 | [Prometheus 監控目標](../services/monitoring.md) · [感測器最新資料時間](../services/influx/influx.md) |
| 更換主機或 NAS | [計算節點](../admin/new-node/new-node.md) · [NAS 共用目錄](../services/nas/nas-webui.md#nfs-exports) · [容量](../../infrastructures/computing-specs.md) |
| 災難復原或交接 | [備份排程與還原檢查](../admin/infrastructure/docker-backup.md) · [維運聯絡人](../team.md) |

## 管理連線 { #management-access }

在私有的 `wangup-ansible` 專案目錄下執行 `ssh -F inventory/ssh_config.vpn wangup-pve` 連入 PVE。要連入 VM 時，在別名後加上 VM 編號，例如以 `ssh -F inventory/ssh_config.vpn wangup-pve-101` 連入 Infra。部分 VM 的主機名稱仍有 `-stage` 後綴，修改前請用 VM 編號和位址確認實際執行服務的主機。

遷移用的 Playbook 可能覆寫線上磁碟或資料。例行排查請先參考上表。憑證、復原檔位置與事故紀錄只放在非公開的維運交接資料中。
