# 研究室常用名詞 { #lab-terminology }

| 名詞 | 在 WangUp 的用途 |
| --- | --- |
| Beast | 研究室閘道，負責路由、內部 DNS 和 UniFi VPN |
| Bastion | SSH 跳板機，將成員的 TCP 連線轉送至四台計算主機 |
| Portal | 管理帳號、查閱文件的網站入口 |
| LDAP | 儲存研究室帳號、群組和 SSH 公鑰的目錄服務 |
| Authelia | 提供登入和多因素驗證的服務 |
| OIDC | 將驗證後的使用者身分傳給 Portal 的協定 |
| DSM | Synology NAS 的網頁管理介面 |
| NFS | 計算主機用來存取共用儲存空間的網路檔案系統 |
| Harbor | 容器映像檔倉庫 |
| SSSD | 在用戶端查詢目錄帳號和 SSH 公鑰的服務 |
| Slurm | 部分高效能運算叢集使用的工作排程系統 |

連線方式請看[連線指南](../user-guide/onboard/access.md)，維運資訊請看[服務對照表](../maintainer/overview/overview.md)。
