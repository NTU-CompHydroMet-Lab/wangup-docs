# 傳輸檔案 { #transfer-files }

[設定 SSH](../onboard/access.md#ssh) 後，在筆電執行以下指令。每次開啟新的終端機工作階段，先向 3080 查詢自己的 [Home NAS 路徑](overview.md#locations)。

```bash
nas=$(ssh up3080 'cd "/home/NAS/house/$USER-$(id -u)" && pwd -P')
```

## 傳輸整個專案目錄 { #a-project-directory }

```bash
rsync -avP --dry-run ./project/ "up3080:${nas:?}/project/"
rsync -avP ./project/ "up3080:${nas:?}/project/"
```

上傳一次，四台主機都能用。若傳輸中斷，重新執行最後一個指令即可續傳。

## 傳輸單一檔案 { #single-files }

```bash
scp "up3080:${nas:?}/project/result.nc" ./
sftp up3080
```

使用圖形介面的 SFTP 工具時，請選擇 `up3080`，並確認工具支援 `ProxyJump`。若要用瀏覽器上傳，請[連上 VPN 後開啟 DSM](synology.md)。
