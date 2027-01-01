# 在 WangUp 使用容器 { #containers-on-wangup }

在計算主機上執行 Podman。映像檔和容器都留在該主機，跨主機共用的檔案請放在 [NAS 個人資料夾](../storage/overview.md#locations)。

## 選擇使用方式 { #choose-a-workflow }

=== "開發專案"

    將[研究室的 Compose 範例](../onboard/development.md#containers)存到專案目錄，方便用 VS Code 或 SSH 登入。

    ```bash
    podman compose up -d
    podman compose exec dev bash
    ```

=== "執行單一指令"

    將 `LAB_IMAGE` 設為含有 `ls` 的 [Harbor 映像檔](../services/harbor.md)，列出共用資料集。

    ```bash
    podman run --rm --userns=keep-id --group-add keep-groups \
      -v /home/NAS/data:/data:ro --entrypoint ls "$LAB_IMAGE" /data
    ```

??? note "映像檔、容器與映像檔倉庫的關係"
    ![映像檔、容器與映像檔倉庫的關係](con-relationship.svg)

## 從 Docker 專案改用 Podman { #docker-vs-podman }

將[研究室 Compose 範例](lab-images.md#recommended-compose-file)中的 `keep-id`、`keep-groups`、NAS 路徑與 GPU 設定套用到原專案。

若服務需要在登出後繼續執行，先查 `loginctl show-user "$USER" -p Linger`。未啟用 Linger 時，最後一個登入工作階段結束後，服務可能跟著停止。

## 重現實驗 { #reproducibility }

記錄[映像檔摘要](../services/harbor.md)、程式碼版本、套件鎖定檔、執行參數及輸入資料版本。使用 [HPC](../../hpc/containers.md) 時，也要在獲配的節點上核對 GPU 驅動程式與路徑。
