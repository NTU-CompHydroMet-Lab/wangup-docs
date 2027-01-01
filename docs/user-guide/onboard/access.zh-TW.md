# 連線到 WangUp { #connect-to-wangup }

## SSH { #ssh }

所有計算主機都透過跳板機 `ssh.lab.wangup.org` 的 **2222** 埠連線，不需要 VPN。

跳板機會查詢 Portal 登記的公鑰。即使已能登入計算主機，也請先到 Portal [上傳公鑰](account.md#upload-your-ssh-key)。

在 `~/.ssh/config` 中，把每個 `YOUR_UID` 換成研究室帳號名稱。若金鑰檔名不同，也請一併修改跳板機和計算主機的 `IdentityFile`。

### 1. 加入跳板機 { #1-add-the-jump-host }

```sshconfig
Host wangup-jump
    HostName ssh.lab.wangup.org
    Port 2222
    User YOUR_UID
    IdentityFile ~/.ssh/WangupServer
    IdentitiesOnly yes
    ForwardAgent no
```

`IdentitiesOnly yes` 只使用設定中指定的金鑰。`ForwardAgent no` 讓 SSH agent 留在筆電上，透過跳板機連線不需要轉送 agent。

### 2. 加入計算主機 { #2-add-your-compute-host }

複製要使用的主機設定。若已有同名區塊，請直接替換。

=== "3080"

    ```sshconfig
    Host up3080
        HostName 10.67.20.236
        Port 22
        User YOUR_UID
        IdentityFile ~/.ssh/WangupServer
        IdentitiesOnly yes
        ForwardAgent no
        ProxyJump wangup-jump
    ```

=== "3090"

    ```sshconfig
    Host up3090
        HostName 10.67.20.64
        Port 22
        User YOUR_UID
        IdentityFile ~/.ssh/WangupServer
        IdentitiesOnly yes
        ForwardAgent no
        ProxyJump wangup-jump
    ```

=== "4090"

    ```sshconfig
    Host up4090
        HostName 10.67.20.91
        Port 22
        User YOUR_UID
        IdentityFile ~/.ssh/WangupServer
        IdentitiesOnly yes
        ForwardAgent no
        ProxyJump wangup-jump
    ```

=== "Ripper"

    ```sshconfig
    Host ripper
        HostName 10.67.20.100
        Port 22
        User YOUR_UID
        IdentityFile ~/.ssh/WangupServer
        IdentitiesOnly yes
        ForwardAgent no
        ProxyJump wangup-jump
    ```

### 3. 連上主機 { #3-connect-to-the-server }

儲存 `~/.ssh/config` 後，在筆電使用第 2 步 `Host` 後面的名稱連線。以 3080 為例。

```bash
ssh up3080
```

在 VS Code 選 **Remote-SSH → Connect to Host**，再選相同的主機名稱。[傳輸檔案](../storage/transfer.md) · [SSH 疑難排解](../faq.md#access)

### 用 SSH 直接進入容器 { #connect-directly-to-a-container }

以 [Compose 範例](development.md#containers)為例，指定主機對外開放的 SSH 連接埠即可進入容器。

```bash
ssh -p 12345 up3080
```

[設定容器的 SSH 別名](development.md#container-alias)

## VPN { #vpn }

連上研究室 VPN 才能開啟 [Synology DSM](../storage/synology.md)。[Portal](https://lab.wangup.org/)、[SSH](#ssh) 和 [Zotero 同步](../storage/synology.md#zotero)不需要 VPN。

1. 安裝 [UniFi Endpoint](https://help.ui.com/hc/en-us/articles/31557476401687-UniFi-Endpoint-User-Guide)。
2. 網域填 `wangup`，用**學校信箱**和**研究室密碼**登入。
3. 開啟 **One-Click VPN**，再開 [Services → Storage](https://lab.wangup.org/services#storage)。若已看到 VPN 提示，按 **Try again**。

!!! warning "盡量一次只使用一個 VPN"
    連 DSM 只需要 One-Click。若必須同時使用 Tailscale 或其他 VPN，遇到 DSM 逾時或 Portal 仍要求連 VPN，請先[檢查 DNS](#check-vpn-dns)。

    **兩台電腦輪流用 One-Click 時，先中斷另一台的連線。** [同一個 UniFi 帳號可同時連一台電腦和一台行動裝置](https://community.ui.com/questions/One-Click-VPN-IP-Address-Conflict/f4fddcb6-3bbc-4b42-a0c2-6c674265a90b)。兩台電腦即使都顯示 *Connected*，仍可能互相干擾。

若看不到 VPN 選項，請聯絡[研究室管理員](../../maintainer/team.md)開通權限。[其他 VPN 用戶端](vpn-clients.md)

??? question "已連線，畫面仍顯示 VPN required"
    連線後重新開啟 [Services](https://lab.wangup.org/services)。若提示仍在，請依 [DNS 檢查步驟](#check-vpn-dns)查詢 `lab.wangup.org`。Portal 也能透過公網開啟，這時可能偵測不到 VPN。

### 同時使用 Tailscale 和 MagicDNS { #tailscale-and-magicdns }

只用 DSM 時，開 One-Click 即可。若還需要 Tailscale Serve，先同時連上兩個 VPN，再開啟 DSM 和 Serve 的網址。兩者都能用就不必改設定。

分流通道（Split Tunnel）決定往研究室 IP 的封包走哪條路。若 DNS 把 `wangup26.synology.me` 解析成公網 IP，Home NAS 仍可能逾時。**連 DSM 請用主機名稱加連接埠**，HTTPS 憑證綁定的是主機名稱。下方 IP 只供核對 DNS。

#### 檢查 VPN 的 DNS 解析 { #check-vpn-dns }

兩個 VPN 都連線時，比對第一個指令（電腦目前使用的 DNS）和第二個指令（WangUp DNS）的結果。測試其他服務時請替換主機名稱。

| 服務 | 主機名稱 | 預期的 IPv4 位址 |
| --- | --- | --- |
| [Home NAS](https://wangup26.synology.me:5001/) | `wangup26.synology.me` | `10.67.20.182` |
| [Data NAS](https://wangup.synology.me:6110/) | `wangup.synology.me` | `10.67.20.139` |
| [Portal](https://lab.wangup.org/) | `lab.wangup.org` | `10.67.30.62` |

=== "macOS"

    ```bash
    dscacheutil -q host -a name wangup26.synology.me
    dig +short @10.67.20.1 wangup26.synology.me A
    ```

=== "Windows PowerShell"

    ```powershell
    Resolve-DnsName wangup26.synology.me -Type A
    Resolve-DnsName wangup26.synology.me -Type A -Server 10.67.20.1
    ```

=== "Linux"

    ```bash
    getent ahostsv4 wangup26.synology.me
    dig +short @10.67.20.1 wangup26.synology.me A
    ```

- **兩者都正確**。保留 DNS 設定，用表格裡包含 HTTPS 連接埠的網址再試一次。若只有瀏覽器失敗，請檢查瀏覽器的安全 DNS 設定。
- **只有 WangUp DNS 正確**。若工作允許，暫停另一個 VPN 再執行第一個指令。若關掉 Tailscale 後恢復正常，請重新連線並[設定 DNS 分流](#keep-tailscale-serve-and-magicdns)。
- **WangUp DNS 查詢失敗**。重新連線 One-Click 再試。若仍失敗，請把兩次查詢結果提供給[研究室管理員](../../maintainer/team.md)。

#### 保留 Tailscale Serve 和 MagicDNS { #keep-tailscale-serve-and-magicdns }

在 tailnet 保持 MagicDNS 開啟。只調整有問題的那台電腦，讓符合自己 tailnet 網域尾碼的查詢交給 [Tailscale 本機解析器](https://tailscale.com/docs/reference/faq/dns-resolv-conf)，WangUp 的主機名稱則交給 One-Click。

| 調整項目 | 調整後的使用方式 |
| --- | --- |
| Tailscale IP 和裝置連線 | 照常使用。 |
| [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) 和完整 MagicDNS 名稱 | 使用原網址，例如 `https://web.tail1234.ts.net`。 |
| `web` 這類簡短名稱 | 若失效，請改用完整名稱 `web.tail1234.ts.net`。 |
| 其他 [tailnet DNS 設定](https://tailscale.com/docs/reference/dns-in-tailscale) | 這台電腦不再自動套用搜尋網域、私人 DNS 區域和 Pi-hole 等全域解析器。 |

若工作仰賴其他私人網域或受管理的 DNS，先詢問管理員。**將 `tail1234.ts.net` 換成自己的網域尾碼**。從裝置的完整 MagicDNS 名稱去掉最前面的裝置名稱和結尾的句點即可。

=== "macOS"

    1. 以管理員身分建立 `/etc/resolver/tail1234.ts.net`。若沒有 `/etc/resolver` 目錄，請先建立。保留已有的檔案，新檔只需填入以下一行。

        ```text
        nameserver 100.100.100.100
        ```

    2. 在這台 Mac 的 Tailscale 偏好設定關閉 **Use Tailscale DNS settings**，或執行 `tailscale set --accept-dns=false`。

    **還原**時重新開啟該選項，只移除剛才建立的檔案。

=== "Windows PowerShell"

    在這台電腦關閉 **Use Tailscale DNS**。以系統管理員身分開啟 PowerShell，用 `Get-DnsClientNrptPolicy -Effective` 檢查 [DNS 原則](https://learn.microsoft.com/en-us/powershell/module/dnsclient/add-dnsclientnrptrule)。若已有涵蓋這個尾碼的規則，請還原設定並詢問管理員。

    以下指令只需執行一次。保留網域前的句點，記下傳回的規則名稱。

    ```powershell
    Add-DnsClientNrptRule -Namespace ".tail1234.ts.net" -NameServers "100.100.100.100" -PassThru |
        Select-Object -ExpandProperty Name
    ```

    **還原**時執行 `Remove-DnsClientNrptRule -Name "<saved rule name>"`，再重新啟用 Tailscale DNS。

=== "Linux"

    這組暫時設定需要已連線的研究室 VPN、[systemd-resolved](https://man7.org/linux/man-pages/man1/resolvectl.1.html) 和 `tailscale0`。先用 `resolvectl status tailscale0` 檢查介面。若已有自訂 DNS 規則，請先詢問管理員。否則，以管理員身分執行以下指令。

    ```bash
    tailscale set --accept-dns=false
    resolvectl dns tailscale0 100.100.100.100
    resolvectl domain tailscale0 '~tail1234.ts.net'
    resolvectl default-route tailscale0 no
    ```

    `resolvectl` 的規則可能在重新開機後失效，Tailscale 偏好設定則會保留。**還原**時執行 `resolvectl revert tailscale0` 和 `tailscale set --accept-dns=true`。

保持兩個 VPN 連線，重新開啟 [Home NAS](https://wangup26.synology.me:5001/) 與自己 tailnet 上原本可用的 Serve 網址。若任一連線失敗，請先還原設定，再[檢查 DNS](#check-vpn-dns)。

## 儲存空間 { #storage }

用研究室 VPN 開啟 [DSM](../storage/synology.md)，或透過計算主機[傳輸檔案](../storage/transfer.md)。
