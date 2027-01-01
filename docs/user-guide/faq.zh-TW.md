# 疑難排解 { #troubleshooting }

## 登入與連線 { #access }

??? question "登入後，Portal 拒絕存取"
    確認登入頁顯示的帳號。若確實是你的帳號，請把帳號名稱、發生時間與錯誤訊息傳給[管理員](../maintainer/team.md)。

??? question "收不到驗證碼，或遺失雙因素驗證裝置"
    檢查學校信箱及垃圾郵件匣。更改信箱時，請使用最新一封信的驗證碼。若無法存取信箱或裝置，請[聯絡維運人員](../maintainer/team.md#maintainer)。

??? question "同時開啟 One-Click VPN 和 Tailscale 時，DSM 連線逾時"
    若工作允許，先暫停 Tailscale，只用 One-Click 重試。兩者都要用時，請先[比對 DNS 查詢結果](onboard/access.md#check-vpn-dns)，再[設定 MagicDNS 和 Tailscale Serve 的 DNS 分流](onboard/access.md#keep-tailscale-serve-and-magicdns)。

??? question "SSH 連不上計算主機"
    若 `wangup-jump` 拒絕金鑰，先[上傳公鑰](onboard/account.md#upload-your-ssh-key)，再核對[跳板機與主機的 SSH 設定](onboard/access.md#ssh)中的帳號和金鑰。若只有容器連不上，檢查[主機端連接埠](onboard/development.md#containers)。

??? question "SSH 提示主機金鑰已變更"
    請先中止連線，另請維運人員核對主機名稱與指紋。確認無誤後，只更新該主機的已知金鑰紀錄。

## 儲存空間與運算 { #storage-and-compute }

??? question "換了主機後找不到專案"
    比對 `hostname` 和 `pwd -P`。各主機的家目錄彼此獨立。建立新目錄前，先核對 [NAS 路徑](storage/overview.md#locations)，並執行 `findmnt -T "/home/NAS/house/$USER-$(id -u)"`。

??? question "主機能讀取檔案，容器卻無法讀取"
    核對[研究室 Compose 範例](containers/lab-images.md#recommended-compose-file)的路徑與 `keep-groups`。若只有容器無法讀取，請將主機名稱、容器名稱和檔案路徑提供給[維運人員](../maintainer/team.md)。

??? question "哪台主機的 GPU 記憶體夠用？"
    先查[硬體規格](../infrastructures/computing-specs.md)，再到目標主機執行 `nvidia-smi`。多節點或需排程的工作請參考 [HPC](../hpc/overview.md)。

## 容器仍在使用舊映像檔 { #stale-image }

用 `podman image inspect IMAGE --format '{{.Digest}}'` 核對摘要。依完整路徑重新下載映像檔，與 Harbor 上的摘要比對。執行中的容器會繼續使用啟動時的版本。重建服務前，請先將工作成果存入掛載目錄。
