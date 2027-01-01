# 選擇映像檔 { #choose-an-image }

從 [Harbor](../services/harbor.md) 複製完整映像檔路徑。標籤可能指向不同版本，發表實驗結果時請記錄映像檔摘要（digest）。

## 開發用映像檔 { #development-images }

研究室的基底映像檔在 `library/devel`。[開發範例](../onboard/development.md#containers)使用的 `kilin/devel` 會在啟動時開啟 SSH。更換映像檔前，先確認該標籤的啟動設定。

```bash
podman image inspect "$LAB_IMAGE" --format '{{.Architecture}} {{.Digest}}'
podman image inspect "$LAB_IMAGE" --format '{{.Config.Entrypoint}} {{.Config.Cmd}}'
```

## 服務用映像檔 { #service-images }

保留服務原有的啟動程序，並掛載要長期保存的資料。私人服務可使用[本機連接埠與 SSH 通道](use-podman.md#interacting-with-a-container)。[其他分享方式](use-podman.md#sharing-a-service)

## 工具用映像檔 { #tool-images }

以唯讀方式掛載 `/home/NAS/data`，結果寫入專案資料夾。[執行單一指令](intro.md#choose-a-workflow)

## 建議的 Compose 設定 { #recommended-compose-file }

--8<-- "snippets/compose-dev.zh-TW.md"

執行 `podman compose config` 檢查變數展開結果。輸出可能含有其他服務的機密資訊，請勿直接分享。啟動方式見[開發環境](../onboard/development.md#containers)，自訂環境見[建置映像檔](building.md)。
