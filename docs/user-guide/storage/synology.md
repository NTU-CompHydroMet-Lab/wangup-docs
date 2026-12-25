# Synology DSM

Connect to [UniFi VPN](../onboard/access.md#vpn) and sign in with your lab account.

| DSM | Open in File Station | Compute path |
| --- | --- | --- |
| [wangup26](https://wangup26.synology.me:5001/) | `home` for your projects | `/home/NAS/house/$USER` |
| [wangup](https://wangup.synology.me:6110/) | `Data` for shared inputs | `/home/NAS/data` |

Use the certificate hostname for each NAS. If the certificate does not match, check VPN DNS and the URL before entering credentials. DSM can ask for its own second factor. Manage your lab password through [Portal Security](https://lab.wangup.org/account#security).

## Zotero

In **Settings → Sync → File Sync**, select **WebDAV** and **HTTPS**. Enter `zotero.lab.wangup.org/home`, sign in with your NAS credentials and select **Verify Server**. Zotero appends `/zotero/` automatically. Sync works without the VPN.

If verification fails, check WebDAV permission and the `home/zotero` folder on wangup26. Use DSM over VPN to manage files.

## File Station

Open **home** on wangup26 once before using your personal folder on compute hosts. Upload a small file there and verify it from a host with `stat "/home/NAS/house/$USER/FILENAME"`. Replace `FILENAME` with the actual name.

Use [rsync](transfer.md) for resumable transfers. If you can enter DSM but a folder is missing, report the NAS name, share and username to the administrator. A VPN connection provides a route to DSM. Share permissions are checked separately.

??? example "Screenshot placeholder · DSM personal folder"
    ![DSM personal folder (placeholder)](../../illustrations/screenshot-placeholder.svg)

    Show **File Station → home** on wangup26 beside the corresponding compute path. Hide filenames and all other users.

??? note "Remote drive controls (outdated)"
    Remote connection options depend on the installed packages and your permissions.

    ![File Station remote connection (outdated)](syn-remote-setup.png){ loading=lazy }
