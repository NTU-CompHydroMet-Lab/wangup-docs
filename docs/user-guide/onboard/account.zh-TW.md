# 設定 WangUp 帳號 { #set-up-your-wangup-account }

歡迎加入 WangUp！這份指南會帶你申請研究室帳號、連上計算主機，並建立存放研究資料的個人資料夾。

## 申請帳號 { #account-application }

將**想使用的帳號名稱**和**學校電子郵件地址**提供給[研究室管理員](../../maintainer/team.md)。

## 首次登入 { #sign-in }

管理員確認帳號建立後，在 [Reset password](https://auth.lab.wangup.org/reset-password/step1) 輸入帳號名稱。開啟信中的連結，設定第一次登入用的密碼。

開啟 [WangUp Portal](https://lab.wangup.org/)，依畫面提示設定雙因素驗證。**不需要連 VPN。**

使用個人裝置時，可在密碼或驗證碼頁勾選「信任這個瀏覽器 30 天」。登出或清除 Cookie 後需要重新驗證。

加入 [GitHub 組織](../../maintainer/admin/new-account/new-account.md#github-membership)時，請提供 GitHub 使用者名稱，並用受邀帳號接受邀請。

## 管理帳號 { #manage-your-account }

| 想做的事 | Account 區塊 | 操作項目 |
| --- | --- | --- |
| 更改信箱 | [Profile](https://lab.wangup.org/account#profile) | Email → Edit |
| 查看所屬群組 | [Profile](https://lab.wangup.org/account#profile) | Groups |
| 更改密碼 | [Security](https://lab.wangup.org/account#security) | Password → Change |
| 管理雙因素驗證 | [Security](https://lab.wangup.org/account#security) | Two-factor authentication → Manage |
| 登記裝置公鑰 | [SSH keys](https://lab.wangup.org/account#keys) | Add SSH key |

## 產生 SSH 金鑰 { #generate-ssh-key }

已有 Ed25519 或 ECDSA（P-256、P-384、P-521）金鑰，可直接[上傳公鑰](#upload-your-ssh-key)。若要建立新金鑰，請在自己的電腦執行以下指令。

```bash
ssh-keygen -t ed25519 -f ~/.ssh/WangupServer
```

私鑰請妥善保存在自己的裝置上。[GitHub 的 SSH 金鑰教學](https://docs.github.com/en/authentication/connecting-to-github-with-ssh/generating-a-new-ssh-key-and-adding-it-to-the-ssh-agent)

## 上傳 SSH 公鑰 { #upload-your-ssh-key }

開啟 [Account → SSH keys](https://lab.wangup.org/account#keys)，按 **Add SSH key**，貼上 `~/.ssh/WangupServer.pub` 的完整一行。**Key name** 會取代公鑰末尾的註解。

??? example "待補截圖 · Portal SSH 公鑰"
    ![Portal 的 SSH 公鑰清單（示意圖）](../../illustrations/screenshot-placeholder.svg)

    畫面應包含 **Account → SSH keys → Add SSH key** 的裝置名稱與公鑰欄位。請使用範例帳號，公鑰欄位留白。

??? note "舊版帳號畫面（已過時）"
    以下是舊版 LAM 操作畫面。目前請使用 Portal 的 **Account → SSH keys**。

    ![登入帳號（已過時）](lam-logging-in.png){ loading=lazy }
    ![選擇帳號（已過時）](lam-selecting-account.png){ loading=lazy }
    ![公鑰擴充功能（已過時）](lam-selecting-ssh-extension.png){ loading=lazy }
    ![編輯公鑰（已過時）](lam-upload-ssh-key.png){ loading=lazy }
    ![儲存公鑰按鈕（已過時）](lam-saving-public-key.png){ loading=lazy }

## 連上計算主機 { #login-into-server }

依[SSH 連線指南](access.md#ssh)設定跳板機和 **3080**，再從自己的電腦連線。

```bash
ssh up3080
```

## 連線到研究室 VPN { #connect-to-the-lab-vpn }

安裝 [UniFi Endpoint](https://help.ui.com/hc/en-us/articles/31557476401687-UniFi-Endpoint-User-Guide)，網域填 `wangup`。用**學校信箱**和**研究室密碼**登入，開啟 **One-Click VPN**。

!!! tip "盡量一次只使用一個 VPN"
    連 [Home NAS](https://lab.wangup.org/services/nas/home) 只需要 One-Click VPN。若也需要 Tailscale，可先同時連線。若 DSM 逾時或 Portal 仍提示要連 VPN，請先[檢查 DNS](access.md#tailscale-and-magicdns) 再調整設定。

[VPN 設定與疑難排解](access.md#vpn) · [其他 VPN 用戶端](vpn-clients.md)

## 啟用 NAS 個人空間 { #initialize-nas-storage }

連上 VPN 後，開啟 [Home NAS](https://lab.wangup.org/services/nas/home) 並登入。第一次請開啟 **File Station → home**，讓系統建立個人資料夾。

在任何計算主機執行 `cd "/home/NAS/house/$USER-$(id -u)"` 都能進入同一個資料夾。[儲存路徑對照](../storage/overview.md#locations)

??? note "舊版 NAS 畫面（已過時）"
    請使用上方的 Home NAS 連結。下方的舊版畫面可能與現況不同。

    ![QuickConnect 入口（已過時）](nas-quickconnection.png){ loading=lazy }
    ![登入 NAS（已過時）](nas-login-account.png){ loading=lazy }
    ![DSM 雙因素驗證設定（已過時）](nas-2fa-setting.png){ loading=lazy }
    ![選擇 DSM 一次性密碼（已過時）](nas-2fa-select-otp.png){ loading=lazy }
    ![DSM 桌面（已過時）](nas-ui-desktop.png){ loading=lazy }
    ![NAS 個人資料夾位置（已過時）](nas-home-path.png){ loading=lazy }

[選擇計算主機](environment.md#gpus) · [啟動開發容器](development.md#containers)
