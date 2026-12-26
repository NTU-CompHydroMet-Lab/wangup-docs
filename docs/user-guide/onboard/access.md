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

If the VPN option is missing, ask the [lab administrator](../../maintainer/team.md) for access. [Other VPN clients](vpn-clients.md)

??? question "I’m connected but still see VPN required"
    Reopen [Services](https://lab.wangup.org/services) in a new browser window. If the message persists, check the DNS results below.

??? question "I can’t open Portal or DSM over VPN"
    Both lookups below should return `10.67.30.62` for Portal. [Check the two NAS addresses](../storage/synology.md) separately.

    === "macOS"

        ```bash
        dscacheutil -q host -a name lab.wangup.org
        dig +short @10.67.20.1 lab.wangup.org
        ```

    === "Linux"

        ```bash
        getent ahostsv4 lab.wangup.org
        dig +short @10.67.20.1 lab.wangup.org
        ```

    === "Windows PowerShell"

        ```powershell
        Resolve-DnsName lab.wangup.org -Type A
        Resolve-DnsName lab.wangup.org -Type A -Server 10.67.20.1
        ```

    If only the second lookup works, check browser secure DNS and [Tailscale](#tailscale-and-magicdns). If both fail, reconnect UniFi Endpoint.

### Tailscale and MagicDNS

With both VPNs connected, use full names such as `lab.wangup.org` and `web.your-tailnet.ts.net` to avoid conflicting search domains.

??? note "macOS fallback when Tailscale overrides lab DNS"
    If your tailnet uses additional private DNS zones, consult its administrator first. A Mac administrator can route just the tailnet suffix to MagicDNS through `/etc/resolver/<actual-tailnet>.ts.net` with the line `nameserver 100.100.100.100`. Preserve existing resolver files.

    Turn off **Use Tailscale DNS settings** on this Mac and retest both full names. Short tailnet names may stop resolving. To undo the change, re-enable Tailscale DNS and remove only the resolver entry you added.

## Storage

Open [DSM](../storage/synology.md) over the lab VPN or [transfer files](../storage/transfer.md) through a compute host.
