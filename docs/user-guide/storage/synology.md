# Synology DSM

Connect to the [lab VPN](../onboard/access.md#vpn), open a NAS below and sign in with your lab account. If you already have the VPN prompt open, select **Try again**.

**Use One-Click VPN on its own when possible.** If you need Tailscale or another VPN at the same time and DSM times out, [check the NAS address your computer is using](../onboard/access.md#check-vpn-dns).

| DSM | Open in File Station | Compute path |
| --- | --- | --- |
| [Home NAS](https://lab.wangup.org/services/nas/home) · DS1823xs+ | `home` for your projects | `/home/NAS/house/$USER-$(id -u)` |
| [Data NAS](https://lab.wangup.org/services/nas/data) · DS923+ | `Data` for shared inputs | `/home/NAS/data` (read-only) |

DSM may prompt you to set up its own two-factor authentication.

??? note "DSM addresses and VPN DNS"
    | Service | Expected HTTPS host and port | VPN DNS answer |
    | --- | --- | --- |
    | Home NAS | `wangup26.synology.me:5001` | `10.67.20.182` |
    | Data NAS | `wangup.synology.me:6110` | `10.67.20.139` |

    Use the hostname for TLS. If a certificate warning appears, stop before entering credentials and check [VPN DNS](../onboard/access.md#vpn).

## Zotero

In **Settings → Sync → File Sync**, select **WebDAV** and **HTTPS**. Copy `zotero.lab.wangup.org/home` from [Services](https://lab.wangup.org/services#storage), enter your NAS credentials and select **Verify Server**. Zotero appends `/zotero/` automatically. Sync works without the VPN.

If verification fails, check WebDAV permission and the `home/zotero` folder on wangup26. Use DSM over VPN to manage files.

## File Station

Open **File Station → home** once on [Home NAS](https://lab.wangup.org/services/nas/home) to create your personal folder. Files you place there appear on all four servers.

Use [rsync](transfer.md) for large transfers. If a folder is missing, send the NAS name, folder and your username to the [administrator](../../maintainer/team.md).

??? example "Screenshot placeholder · DSM personal folder"
    ![DSM personal folder (placeholder)](../../illustrations/screenshot-placeholder.svg)

    Show **File Station → home** on wangup26 beside the corresponding compute path. Hide filenames and all other users.

??? note "Remote drive controls (outdated)"
    Remote connection options depend on the installed packages and your permissions.

    ![File Station remote connection (outdated)](syn-remote-setup.png){ loading=lazy }
