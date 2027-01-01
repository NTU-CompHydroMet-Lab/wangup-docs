以下以 `up3080` 和研究室的[開發映像檔](https://github.com/NTU-CompHydroMet-Lab/containerfiles/tree/main/kilin/devel)為例。請自訂容器名稱並選擇未使用的連接埠。沒有 GPU 的主機請移除 `devices`。

```yaml linenums="1" title="compose.yml"
x-podman:
  in_pod: false
services:
  dev:
    image: registry.lab.wangup.org/kilin/devel:0.21-cuda13.5.0
    container_name: example-container # (1)!
    hostname: up3080-example-container # (2)!
    init: true # (3)!
    userns_mode: "keep-id" # (4)!
    group_add:
      - keep-groups # (5)!
    working_dir: "${HOME}"
    shm_size: '32g'

    ports:
      - "12345:22" # (6)!

    environment:
      - ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}
      - OPENAI_API_KEY=${OPENAI_API_KEY}

    volumes:
      - ${HOME}:${HOME}:bind
      - /home/NAS/data:/home/NAS/data:ro
      - /home/NAS/house:/home/NAS/house
      - ${HOME}/.cache/uv:/opt/uv-cache         # (7)!
      - ${HOME}/.ssh/container-keys:/etc/ssh/host_keys
      - /etc/hostname:/run/host-hostname:ro
      - /var/lib/sss/pipes:/var/lib/sss/pipes
      - /var/lib/sss/mc:/var/lib/sss/mc:ro

    command: ["sleep", "infinity"]
    devices:
      - nvidia.com/gpu=all
```

1. 在這台主機上選一個不重複的名稱，例如 `yourname-dev`。
2. 容器主機名稱可自訂。SSH 透過唯讀掛載的 `/run/host-hostname` 辨識計算主機。
3. init 程序負責處理訊號與回收已結束的子程序。
4. `keep-id` 保留你的 UID 和 GID，讓共用檔案的擁有者一致。
5. `keep-groups` 保留附加群組，供存取裝置和共用檔案。
6. `12345` 是主機連接埠。映像檔的啟動程序會先在容器內的 `22` 埠啟動 SSH，再執行 `sleep infinity`。
7. uv 快取放在主機上，重建容器後仍可使用。

請用啟動容器的研究室帳號登入，且須具備該計算主機的 SSH 權限。從 0.20 升級時，先備份掛載目錄以外的檔案，再加上主機名稱掛載並重建容器。若無法辨識主機，工作仍會執行，SSH 則不會啟用。

家目錄採[非遞迴掛載](https://github.com/NTU-CompHydroMet-Lab/containerfiles/blob/main/example/home-mount.md)，會略過裡面的其他掛載點。另行掛載 NAS 可讓專案的符號連結繼續生效。SSSD 負責查詢帳號與 SSH 公鑰，`container-keys` 則保留容器的 SSH 主機金鑰。

映像檔能讀取你的家目錄與傳入的 API 金鑰，請選用可信任的映像檔。用不到的金鑰請留空。
