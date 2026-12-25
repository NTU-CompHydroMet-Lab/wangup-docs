# Connect to WangUp

## SSH

All four compute hosts use the same jump host, `ssh.lab.wangup.org` on port `2222`.

[Upload your public key](account.md#upload-your-ssh-key), then edit `~/.ssh/config`. Replace `YOUR_UID` in both entries with your lab username. If you named your key differently, update `IdentityFile`.

**1. Add the jump host once.**

```sshconfig
Host wangup-jump
    HostName ssh.lab.wangup.org
    Port 2222
    User YOUR_UID
    IdentityFile ~/.ssh/WangupServer
    IdentitiesOnly yes
    ForwardAgent no
```

**2. Add the machines you use.** Replace any existing entry with the same name.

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

    Run `ssh up3080` or select **up3080** in VS Code Remote-SSH.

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

    Run `ssh up3090` or select **up3090** in VS Code Remote-SSH.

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

    Run `ssh up4090` or select **up4090** in VS Code Remote-SSH.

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

    Run `ssh ripper` or select **ripper** in VS Code Remote-SSH.

On your first connection, verify the jump host and compute host fingerprints with a maintainer. The same aliases work for [file transfers](../storage/transfer.md). [Troubleshoot SSH](../faq.md#access).

### Container SSH { #connect-directly-to-a-container }

With `12345:22` in [Compose](development.md#containers), `ssh up3080` opens the host and **`ssh -p 12345 up3080`** opens the container. Substitute your published port or [save a container alias for VS Code](development.md#container-alias).

## VPN

Use **UniFi Endpoint → One-Click VPN** for [DSM](../storage/synology.md). The [Portal](https://lab.wangup.org/), SSH through the jump host and [Zotero sync](../storage/synology.md#zotero) work without a VPN.

??? question "Portal won’t open over VPN"
    Public DNS points the Portal to Beast. With UniFi split DNS active, both lookups below should return `10.67.30.62` for the direct route to Infra.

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

    If only the direct lookup works, check VPN DNS selection and browser secure DNS. If both fail, reconnect UniFi and check the route to the resolver. A correct lookup with a connection timeout points to routing, firewall policy or service availability.

### Tailscale and MagicDNS

With both VPNs connected, use full names such as `lab.wangup.org` and `web.your-tailnet.ts.net` to avoid conflicting search domains.

??? note "macOS fallback when Tailscale overrides lab DNS"
    If your tailnet uses additional private DNS zones, consult its administrator first. A Mac administrator can route just the tailnet suffix to MagicDNS through `/etc/resolver/<actual-tailnet>.ts.net` with the line `nameserver 100.100.100.100`. Preserve existing resolver files.

    Turn off **Use Tailscale DNS settings** on this Mac and retest both full names. Short tailnet names may stop resolving. To undo the change, re-enable Tailscale DNS and remove only the resolver entry you added.

## Storage

Open [DSM](../storage/synology.md) over the lab VPN or [transfer files](../storage/transfer.md) through a compute host.
