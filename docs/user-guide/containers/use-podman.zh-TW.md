# 使用 Podman { #using-podman }

以下指令請在要執行容器的計算主機上操作。

## 下載映像檔 { #pulling-images }

將 `PROJECT/IMAGE:TAG` 換成 [Harbor 上的映像檔路徑](../services/harbor.md)。需要重現實驗時，請核對映像檔摘要（digest）。

```bash
podman login registry.lab.wangup.org
export LAB_IMAGE=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman pull "$LAB_IMAGE"
podman image inspect "$LAB_IMAGE" --format '{{.Digest}}'
```

## 啟動容器 { #running-an-image }

=== "執行單一指令"

    ```bash
    podman run --rm --userns=keep-id -v "$PWD:/workspace:ro" -w /workspace "$LAB_IMAGE" pwd
    ```

    目前的目錄會以唯讀方式掛載到 `/workspace`。

=== "啟動專案服務"

    儲存 [Compose 範例](lab-images.md#recommended-compose-file)，在專案目錄執行以下指令。

    ```bash
    podman compose up -d
    podman compose ps
    podman compose exec dev bash
    ```

    `dev` 是服務名稱。若直接用 `podman exec`，請填入 `podman ps` 列出的容器名稱或 ID。

## 進入容器 { #interacting-with-a-container }

在筆電設定[容器別名](../onboard/development.md#container-alias)後，執行 `ssh myproject`。若已登入 3080，執行 `podman compose exec dev bash`。

### 私人服務只監聽本機 { #keep-private-services-on-loopback }

假設容器內的服務監聽 `0.0.0.0:8888`，請在 Compose 加入 `"127.0.0.1:18888:8888"` 這筆對應，放在該服務的 `ports` 清單，並保留 SSH 設定。其他主機無法直連，但同一台 3080 上的其他使用者仍能連線，請保留登入驗證。

在 3080 執行 `podman compose up -d` 套用設定。接著在筆電建立 SSH 通道，再用瀏覽器開啟 `http://127.0.0.1:18888`。

```bash
ssh -N -L 127.0.0.1:18888:127.0.0.1:18888 up3080
```

### 分享服務 { #sharing-a-service }

| 分享對象 | 連線方式 |
| --- | --- |
| 自己的 tailnet | 若服務也有執行 Tailscale，可透過 [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) 分享給獲准的裝置，免開 SSH 通道。 |
| 研究室內網 | 將對應改成 `"10.67.20.236:18888:8888"`，再執行 `podman compose up -d`。能連上該連接埠的人都能存取，包含其他跳板機使用者。請啟用身分驗證，敏感資料須用 HTTPS 傳輸。 |
| 需要研究室網址 | [發布網站](publish.md){ #publish-a-website }，選擇 Team、Personal 或 Public。Team 和 Personal 可[用 FastAPI 取得登入者身分](publish.md#identify-a-signed-in-visitor){ #identify-a-signed-in-visitor }。 |

## 服務疑難排解 { #diagnose-a-service }

| 狀況 | 在主機上檢查 |
| --- | --- |
| 容器已停止 | `podman ps -a` 和 `podman logs --tail 50 NAME` |
| 找不到檔案 | `podman inspect NAME --format '{{json .Mounts}}'` 和 `podman exec NAME id` |
| 映像檔不符 | 比對執行中容器的映像檔 ID 與 `podman images --no-trunc` 的結果 |
| 找不到 GPU | 先在主機執行 `nvidia-smi`，若有安裝 NVIDIA 工具再查 `nvidia-ctk cdi list` |
| 磁碟空間不足 | 用 `podman system df -v` 查看映像檔、各層和儲存卷的用量 |

## 清理容器 { #cleanup }

移除容器前，先將結果存到 NAS 個人資料夾。若只想暫停專案，執行 `podman compose stop` 即可保留容器。
