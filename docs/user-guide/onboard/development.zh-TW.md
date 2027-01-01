# 開發環境 { #development }

這裡以 `up3080` 上的 Podman 和 [Home NAS](../storage/synology.md) 上的專案為例。除非另有註明，指令都在 3080 執行。

## 設定工作目錄 { #set-up-your-workspace }

建立專案前，先[連上 3080](access.md#ssh) 並[確認 NAS 已掛載](../storage/overview.md#managing-files)。

```bash
nas="/home/NAS/house/$USER-$(id -u)"
cd "$nas" && mkdir -p projects/demo datasets && cd projects/demo
```

??? note "選用設定 · 在每台主機建立捷徑"
    **專案與個人資料集**

    用符號連結在各台主機存取自己的 NAS 資料夾。研究室共用的唯讀資料集仍在 `/home/NAS/data`。若已有同名檔案或目錄，請略過該捷徑。

    ```bash
    nas="/home/NAS/house/$USER-$(id -u)"
    ln -sT "$nas/projects" ~/projects
    ln -sT "$nas/datasets" ~/datasets
    ```

    **AI 助理的設定與歷史紀錄**

    將 `~/.claude` 或 `~/.codex` 連到 NAS，換主機後就能接續工作。這些目錄可能含有存取權杖和對話紀錄，請先確認 NAS 目錄只有自己能讀取。若同時在多台主機執行助理，使用中的資料庫請留在各自主機。

    ```bash
    nas="/home/NAS/house/$USER-$(id -u)"
    mkdir -p -m 700 "$nas/.dotfiles/.claude" "$nas/.dotfiles/.codex"
    ln -sT "$nas/.dotfiles/.claude" ~/.claude
    ln -sT "$nas/.dotfiles/.codex" ~/.codex
    ```

    **應用程式設定**

    在 `~/.config` 下逐一連結工具的設定目錄，讓快捷鍵和編輯器設定保持一致。各主機專屬的路徑、socket 和快取請留在本機。只連結已在 NAS 設定好的目錄。

    ```bash
    nas="/home/NAS/house/$USER-$(id -u)"
    mkdir -p ~/.config
    test -d "$nas/.dotfiles/.config/nvim" && ln -sT "$nas/.dotfiles/.config/nvim" ~/.config/nvim
    test -d "$nas/.dotfiles/.config/tmux" && ln -sT "$nas/.dotfiles/.config/tmux" ~/.config/tmux
    ```

## VS Code Remote { #vs-code-remote }

選擇 **Remote-SSH → Connect to Host → up3080**。在遠端終端機執行下方 Compose 指令，再用新視窗[連入容器](#container-alias)。

## 容器 { #containers }

在 3080 的專案目錄操作。先到 [Harbor](../services/harbor.md) 核對映像檔標籤，再確認選用的連接埠未被占用。最後一個指令應無輸出。

```bash
podman login registry.lab.wangup.org
ss -H -ltn 'sport = :12345'
```

在 3080 建立本機快取與 SSH 主機金鑰目錄。將範例存為專案目錄中的 `compose.yml`，填入選好的映像檔標籤與連接埠。

```bash
mkdir -p ~/.cache/uv ~/.ssh/container-keys
```

--8<-- "snippets/compose-dev.zh-TW.md"

其他成員也能透過跳板機連到這個 SSH 埠。私人服務請[限制在本機](../containers/use-podman.md#interacting-with-a-container)，共用服務可[透過 Portal 發布](../containers/publish.md)。

啟動容器並檢查 SSH 連接埠。

```bash
podman compose up -d
podman compose ps
podman port example-container 22/tcp
```

最後一個指令請換成自己的容器名稱。輸出應包含剛才設定的主機連接埠。容器停止或 SSH 連不上時，在 3080 執行 `podman compose logs dev`。

### 從筆電連線 { #container-alias }

指定 3080 上對應的連接埠，就能直接登入容器。

```bash
ssh -p 12345 up3080
```

在 `~/.ssh/config` 加入別名，方便從終端機、編輯器或檔案傳輸工具重複使用。帳號、金鑰和跳板機沿用 [SSH 連線設定](access.md#ssh)。

```sshconfig
Host myproject
    HostName 10.67.20.236
    Port 12345
    User YOUR_UID
    IdentityFile ~/.ssh/WangupServer
    IdentitiesOnly yes
    ForwardAgent no
    ProxyJump wangup-jump
```

```bash
ssh myproject
```

在 VS Code 選 **Remote-SSH → Connect to Host → myproject**，開啟 Home NAS 上同一個 `projects/demo` 資料夾。

??? example "待補截圖 · VS Code Remote-SSH"
    ![VS Code Remote-SSH（示意圖）](../../illustrations/screenshot-placeholder.svg)

    顯示含 **up3080** 和 **myproject** 的主機選單，以及連入容器後的遠端連線標示。裁掉其他主機和專案路徑。

??? note "舊版 Compose 與編輯器畫面（已過時）"
    舊圖的掛載和 SSH 設定已變更，請以上方的路徑及跳板機為準。

    ![透過 IDE 啟動 Compose（已過時）](con-ide-compose-up.png){ loading=lazy }
    ![從終端機啟動 Compose（已過時）](con-term-compose-up.png){ loading=lazy }
    ![在 IDE 建立 SSH 連線（已過時）](con-ide-ssh-con.png){ loading=lazy }
    ![從終端機建立 SSH 連線（已過時）](con-term-ssh-con.png){ loading=lazy }

## 停止與重新啟動 { #stopping-and-restarting }

在主機執行 `podman compose stop` 和 `podman compose start`。重建容器前，請先把變更存到掛載目錄。[Podman 疑難排解](../containers/use-podman.md#diagnose-a-service)
