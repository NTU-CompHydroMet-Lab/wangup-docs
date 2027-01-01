# Synology DSM { #synology-dsm }

連上[研究室 VPN](../onboard/access.md#vpn)，開啟下表的 NAS，用研究室帳號登入。若停在 VPN 提示頁，請按 **Try again**。

**盡量只開 One-Click VPN。** 若必須同時使用 Tailscale 或其他 VPN，且 DSM 連線逾時，請[檢查電腦實際連線的 NAS 位址](../onboard/access.md#check-vpn-dns)。

| DSM | File Station 資料夾 | 計算主機上的路徑 |
| --- | --- | --- |
| [Home NAS](https://lab.wangup.org/services/nas/home) · DS1823xs+ | `home` 存放個人專案 | `/home/NAS/house/$USER-$(id -u)` |
| [Data NAS](https://lab.wangup.org/services/nas/data) · DS923+ | `Data` 存放共用資料集 | `/home/NAS/data`（唯讀） |

DSM 可能會另外要求設定雙因素驗證。

??? note "DSM 網址與 VPN 的 DNS 解析"
    | 服務 | HTTPS 主機名稱與連接埠 | VPN 的 DNS 回應 |
    | --- | --- | --- |
    | Home NAS | `wangup26.synology.me:5001` | `10.67.20.182` |
    | Data NAS | `wangup.synology.me:6110` | `10.67.20.139` |

    TLS 驗證需使用主機名稱。若出現憑證警告，先不要輸入帳號密碼，請檢查 [VPN 的 DNS 設定](../onboard/access.md#vpn)。

## Zotero { #zotero }

在 **Settings → Sync → File Sync** 選 **WebDAV** 和 **HTTPS**。從 [Services](https://lab.wangup.org/services#storage) 複製 `zotero.lab.wangup.org/home`，輸入 NAS 帳號密碼並按 **Verify Server**。Zotero 會自動補上 `/zotero/`。同步時不需要 VPN。

若驗證失敗，請檢查 WebDAV 權限與 wangup26 上的 `home/zotero` 資料夾。要在 DSM 管理檔案時，請先連 VPN。

## File Station { #file-station }

首次使用 [Home NAS](https://lab.wangup.org/services/nas/home) 時，開啟 **File Station → home** 建立個人資料夾。放進去的檔案在四台計算主機都能看到。

大量傳輸請用 [rsync](transfer.md)。若找不到資料夾，請把 NAS 名稱、資料夾和帳號名稱提供給[管理員](../../maintainer/team.md)。

??? example "待補截圖 · DSM 個人資料夾"
    ![DSM 個人資料夾（示意圖）](../../illustrations/screenshot-placeholder.svg)

    並列 wangup26 的 **File Station → home** 與計算主機上的對應路徑。請遮蔽檔名及其他使用者資訊。

??? note "遠端磁碟操作畫面（已過時）"
    可用的遠端連線選項依已安裝的套件及你的權限而定。

    ![File Station 遠端連線（已過時）](syn-remote-setup.png){ loading=lazy }
