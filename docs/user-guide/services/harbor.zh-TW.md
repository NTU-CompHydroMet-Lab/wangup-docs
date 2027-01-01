# Harbor 映像檔倉庫 { #harbor-registry }

到 [Harbor](https://registry.lab.wangup.org/) 尋找適合專案的映像檔。

依序開啟 **Projects → repository → artifact**。在計算主機上，將 `PROJECT/IMAGE:TAG` 換成選好的映像檔路徑。

```bash
podman login registry.lab.wangup.org
export LAB_IMAGE=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman pull "$LAB_IMAGE"
podman image inspect "$LAB_IMAGE" --format '{{.Digest}}'
```

將映像檔摘要和實驗紀錄一起保存。若要發布，先申請專案寫入權限，再依[建置與推送步驟](../containers/building.md#building-and-pushing)操作。

| 錯誤訊息 | 檢查項目 |
| --- | --- |
| Authentication required | 在執行 Podman 的同一台主機，用相同的 Unix 帳號登入。 |
| Access denied | 確認已加入專案，且有下載或推送權限。 |
| Manifest unknown | 核對倉庫路徑、標籤和平台。 |
| Certificate error | 檢查主機名稱、DNS、系統時間與 CA 信任設定。請保留 TLS 憑證驗證。 |
