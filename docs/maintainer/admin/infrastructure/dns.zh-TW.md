# DNS 與服務路由 { #dns-and-service-routing }

Beast 負責內部 DNS 解析。公用 DNS 只發布核准的對外入口。請用服務的主機名稱連線，讓 TLS 和 Traefik 正確選擇憑證與網站。

## 服務入口 { #entry-points }

### 研究網站 { #research-websites }

每筆申請在 `custom.wangup.org` 下保留一層子網域。萬用 DNS 紀錄將流量導向入口，Traefik 透過 DNS-01 取得共用的 `*.custom.wangup.org` 憑證，再以個別 Host 規則分流。尚未發布的名稱可能通過 TLS 驗證後回傳 404。憑證不涵蓋上層網域或更深層的子網域。

[自助發布的網站](../../../user-guide/containers/publish.md)每次建立後端 TCP 連線時，閘道都會查核連接埠擁有者。查核用的受限本機帳號與成員帳號分開。Team 和 Personal 另需身分驗證閘道及受保護的主機連接埠。驗收時要測試允許與拒絕兩種情境。撤下網站後，後端仍會執行，萬用憑證也會保留。

### 其他入口 { #other-entry-points }


| 來源 | 入口 | 目的地 |
| --- | --- | --- |
| 公網網站 | 核准的 HTTPS 網址 → Beast WAN 443 | Infra 101 → Traefik → 服務 |
| Portal | `lab.wangup.org` | 公網經 Beast，內網經 `10.67.30.62`。兩者都需要登入與多因素驗證。 |
| Zotero | `zotero.lab.wangup.org` | Traefik → DS1823 WebDAV（HTTPS 5006），需 NAS 帳號密碼。 |
| 計算主機 | `registry.lab.wangup.org` 和 `ldap.lab.wangup.org` | Infra `10.67.30.62`，依序使用 HTTPS 和 LDAPS |
| 成員 | `ssh.lab.wangup.org` TCP 2222 | Beast WAN 或 VPN → 跳板機 `10.67.40.110:2222` |
| 管理員 | 管理用 VPN | PVE `10.67.30.10:8006` 和核准的管理用 SSH 入口 |
| VPN 與監控 | `wangup26.synology.me`／`wangup.synology.me` | `nas1823.lab.wangup.org`／`nas923.lab.wangup.org` → `10.67.20.182`／`10.67.20.139` |

UniFi One-Click VPN 使用 `192.168.9.0/24`。研究室三個子網路（`10.67.20.0/24`、`10.67.30.0/24`、`10.67.40.0/24`）的流量，以及 `lab.wangup.org`、其子網域和兩台 NAS 主機名稱的查詢，都要經過 Beast。VPN 用戶端向 `10.67.20.1` 查詢研究室網域。核對系統解析結果和直接查詢結果。即使缺少路由或存取權限，DNS 仍可能回傳內部 IP。NAS 別名要與憑證所列名稱一致。

重建 VPN 伺服器後，比對實際用戶端網段、VM 的管理規則和 DSM 防火牆規則。核對 Beast 上的管理員來源位址分配，再分別測試成員 HTTPS 和管理用 SSH。詳見 [PVE 網路設定](../../hardwares/network/network.md)。

## 計算主機與跳板機 { #compute-and-bastion }

| 主機 | 位址 |
| --- | --- |
| `up3080` | `10.67.20.236` |
| `up3090` | `10.67.20.64` |
| `up4090` | `10.67.20.91` |
| `ripper` | `10.67.20.100` |

跳板機要求帳號屬於 `team` 且 SSSD 查得到公鑰。`guests` 和 `graduate` 一律拒絕，即使同時屬於 `team` 也一樣。

成員的 TCP 轉送目的地只允許上表四個 IP。Beast、VM 對外防火牆和成員 sshd 的 [PermitOpen](https://man.openbsd.org/sshd_config#PermitOpen) 設定要一致。各目的地填 IP 加 `:*`。保留 `MaxSessions 0` 和 `AllowTcpForwarding local`。公網入口維持 TCP 2222。

通過驗證的成員都能嘗試連到這四個位址的各個服務。用 `ss -lnt` 檢查計算主機開放的連接埠。私人工具只監聽本機，管理服務及 exporter 另以主機防火牆與服務驗證保護。測試成員能否登入主機的 22 埠及已知的容器 SSH 埠。確認仍無法在跳板機開互動式 Shell，也無法轉送至 NAS 或 PVE。

跳板機另需透過 LDAPS 連到 Infra。管理用 SSH 獨立使用 22 埠。請在每台計算主機確認回到跳板機的路由。

## 資料服務 { #data-services }

收集程式和 API 用戶端使用 `https://influxdb.lab.wangup.org` 與 `https://raingauge.lab.wangup.org`。Infra 的 Traefik 分別轉送到 Data `10.67.30.102` 的 TCP 8086 和 8001。後端只需允許 Infra 連入這兩個埠。Grafana、Prometheus 和 Wangbot 走內網。

## 驗收 { #checks }

在計算主機比對系統 DNS 和 Beast 的解析結果。檢查映像檔倉庫的回應，以及回程流量走哪張網卡。

```bash
getent ahostsv4 registry.lab.wangup.org
dig +short @10.67.20.1 registry.lab.wangup.org
curl -sS -o /dev/null -w '%{remote_ip} %{http_code}\n' https://registry.lab.wangup.org/v2/
ip route get 10.67.40.110
```

未登入倉庫時可能收到 HTTP 401。請另外測試登入後能否下載映像檔。在 Infra 分別檢查 8086 的 `/health` 和 8001 的 `/healthz`。若後端健康但 HTTPS 連線出錯，請檢查路由、憑證和上游設定。
