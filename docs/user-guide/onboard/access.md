# Connect to WangUp

## SSH

Connect to any compute host through `ssh.lab.wangup.org` on port **2222**. No VPN is required.

[Upload your public key](account.md#upload-your-ssh-key) to the Portal, even if it already works on a compute host. The jump host checks the Portal key.

In `~/.ssh/config`, replace `YOUR_UID` with your lab username throughout. If you named your key differently, update `IdentityFile` in both entries.

### 1. Add the jump host

```sshconfig
Host wangup-jump
    HostName ssh.lab.wangup.org
    Port 2222
    User YOUR_UID
    IdentityFile ~/.ssh/WangupServer
    IdentitiesOnly yes
    ForwardAgent no
```

`IdentitiesOnly yes` limits SSH to the configured keys. `ForwardAgent no` keeps your laptop’s SSH agent private. The jump works without agent forwarding.

### 2. Add your compute host

Copy the block for each machine you use. Replace any existing block with the same name.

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

### 3. Connect to the server

Save `~/.ssh/config`. On your laptop, use the name after `Host` in step 2. For 3080, run

```bash
ssh up3080
```

In VS Code, select **Remote-SSH → Connect to Host** and choose the same host name. [Transfer files](../storage/transfer.md) · [Troubleshoot SSH](../faq.md#access)

### Container SSH { #connect-directly-to-a-container }

For the [Compose example](development.md#containers), use the published port to enter the container directly.

```bash
ssh -p 12345 up3080
```

[Save a container SSH alias](development.md#container-alias)

## VPN

Use the lab VPN to open [Synology DSM](../storage/synology.md). [Portal](https://lab.wangup.org/), [SSH](#ssh) and [Zotero sync](../storage/synology.md#zotero) work without it.

1. Install [UniFi Endpoint](https://help.ui.com/hc/en-us/articles/31557476401687-UniFi-Endpoint-User-Guide).
2. Enter `wangup` as the domain. Sign in with your **university email** and **lab password**.
3. Turn on **One-Click VPN** and open [Services → Storage](https://lab.wangup.org/services#storage). If a VPN prompt is already open, select **Try again**.

!!! warning "Use one VPN at a time when possible"
    One-Click alone is enough for DSM. Need Tailscale or another VPN too? If DSM times out or the Portal still asks for a VPN, [check DNS](#check-vpn-dns).

    **One-Click on two computers.** Disconnect the other computer before switching. [One UniFi account supports one computer and one mobile device at a time](https://community.ui.com/questions/One-Click-VPN-IP-Address-Conflict/f4fddcb6-3bbc-4b42-a0c2-6c674265a90b). Two computers can interrupt each other even when both say *Connected*.

If the VPN option is missing, ask the [lab administrator](../../maintainer/team.md) for access. [Other VPN clients](vpn-clients.md)

??? question "I’m connected but still see VPN required"
    Reopen [Services](https://lab.wangup.org/services) after connecting. If the prompt persists, run the [DNS checks](#check-vpn-dns) for `lab.wangup.org`. The Portal also opens on its public address, even when it cannot detect the VPN.

### Tailscale and MagicDNS

For DSM alone, use One-Click. To use Tailscale Serve at the same time, connect both VPNs and try opening DSM and your Serve URL. If both work, keep your settings.

Split tunneling routes traffic to lab IPs. If DNS gives your browser a public IP for `wangup26.synology.me`, Home NAS can still time out. **Open DSM by hostname and port.** The IPs below are for checking DNS. The HTTPS certificates cover the hostnames.

#### Check VPN DNS

With both VPNs connected, compare the first lookup (your computer) with the second (WangUp DNS). Replace the hostname to test another service.

| Service | Hostname | Expected IPv4 |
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

- **Both return the expected IP.** Keep your DNS settings. Try the service link above with its HTTPS port. If only the browser fails, check its Secure DNS settings.
- **Only WangUp DNS is correct.** If you can safely pause the other VPN, repeat the first lookup without it. If pausing Tailscale fixes the result, reconnect it and [set up split DNS](#keep-tailscale-serve-and-magicdns).
- **WangUp DNS fails.** Reconnect One-Click and retry. If it still fails, send both results to the [lab administrator](../../maintainer/team.md).

#### Keep Tailscale Serve and MagicDNS

Keep MagicDNS enabled for your tailnet. On the affected computer only, send names ending in your tailnet’s suffix to [Tailscale’s local resolver](https://tailscale.com/docs/reference/faq/dns-resolv-conf). Leave WangUp names to One-Click.

| After this change | What to expect |
| --- | --- |
| Tailscale IPs and device connections | Keep using them as usual. |
| [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) and full MagicDNS names | Use the original URL, for example `https://web.tail1234.ts.net`. |
| Short names such as `web` | Use `web.tail1234.ts.net` if the short name stops working. |
| Other [tailnet DNS settings](https://tailscale.com/docs/reference/dns-in-tailscale) | This computer stops automatically applying search domains, private DNS zones and global resolvers such as Pi-hole. |

If you rely on other private domains or managed DNS, check with your administrator first. **Replace `tail1234.ts.net` with your own suffix** from a device’s full MagicDNS name. Leave out the device name and any trailing dot.

=== "macOS"

    1. Create `/etc/resolver/tail1234.ts.net` as an administrator. Create the `/etc/resolver` directory if needed. Preserve any existing file. The new file needs just one line.

        ```text
        nameserver 100.100.100.100
        ```

    2. In Tailscale preferences, turn off **Use Tailscale DNS settings** on this Mac, or run `tailscale set --accept-dns=false`.

    **Undo** by re-enabling the setting and removing only the file you created.

=== "Windows PowerShell"

    Turn off **Use Tailscale DNS** on this PC. In an administrator PowerShell, check [DNS policies](https://learn.microsoft.com/en-us/powershell/module/dnsclient/add-dnsclientnrptrule) with `Get-DnsClientNrptPolicy -Effective`. If a rule already covers your suffix, restore the setting and ask your administrator.

    Run once and save the returned rule name. Keep the leading dot.

    ```powershell
    Add-DnsClientNrptRule -Namespace ".tail1234.ts.net" -NameServers "100.100.100.100" -PassThru |
        Select-Object -ExpandProperty Name
    ```

    **Undo** with `Remove-DnsClientNrptRule -Name "<saved rule name>"` and re-enable Tailscale DNS.

=== "Linux"

    This temporary setup requires a working lab VPN, [systemd-resolved](https://man7.org/linux/man-pages/man1/resolvectl.1.html) and `tailscale0`. Check `resolvectl status tailscale0`. If you have custom DNS rules on that interface, ask your administrator first. Otherwise run as administrator.

    ```bash
    tailscale set --accept-dns=false
    resolvectl dns tailscale0 100.100.100.100
    resolvectl domain tailscale0 '~tail1234.ts.net'
    resolvectl default-route tailscale0 no
    ```

    The `resolvectl` rules are temporary and may need reapplying after a restart. The Tailscale preference persists. **Undo** with `resolvectl revert tailscale0` and `tailscale set --accept-dns=true`.

With both VPNs on, reopen [Home NAS](https://wangup26.synology.me:5001/) and a working Serve URL from your own tailnet. If either fails after the change, undo it and repeat the [DNS checks](#check-vpn-dns).

## Storage

Open [DSM](../storage/synology.md) over the lab VPN or [transfer files](../storage/transfer.md) through a compute host.
