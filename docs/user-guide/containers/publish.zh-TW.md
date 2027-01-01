# 發布網站 { #publish-a-website }

在計算主機上啟動 HTTP 服務後，就能透過 Portal 申請 WangUp 網址。Portal 會設定 HTTPS，也能替網站驗證訪客身分。如果只想從自己的筆電連線，用 [SSH 通道](use-podman.md#keep-private-services-on-loopback)就夠了。

## 1. 選擇誰可以瀏覽 { #1-choose-who-can-visit }

研究室成員須有該主機的 SSH 登入權限。發布 **Public** 網站還要加入 `publishers` 群組。可在 [Account → Profile → Groups](https://lab.wangup.org/account#profile) 查看自己的群組。

| 模式 | 誰可以瀏覽 | 主機連接埠 |
| --- | --- | --- |
| Team | 研究室成員 | 60999–65535 |
| Personal | 僅限本人 | 60999–65535 |
| Public | 任何人 | 1024–60998 |

Team 和 Personal 由 Portal 驗證身分。Public 網站如需登入，請自行實作。

## 2. 設定 HTTP 連接埠 { #2-map-the-http-port }

以 3080 上的 **Team** 網站為例。讓容器內的程式監聽 `0.0.0.0:8080`，在 Compose 的服務設定中加入以下對應。主機端請選尚未使用的連接埠。

```yaml
ports:
  - "10.67.20.236:61001:8080"
```

用自己的研究室帳號在 3080 的專案目錄執行以下指令。Portal 會確認監聽該連接埠的程序屬於你，並檢查 `GET /` 是否回傳 2xx 或 401。

```bash
podman compose up -d
podman compose ps
```

!!! warning "受保護的網站只留一個入口"
    Team 和 Personal 的主機連接埠只接受閘道連線。若另開連接埠或通道，訪客可能繞過登入驗證。容器的 SSH 請使用保護範圍以外的連接埠。瀏覽器到閘道使用 HTTPS，閘道到主機使用 HTTP 明文傳輸。

## 3. 申請網址 { #3-request-a-url }

開啟 [Account → My services](https://lab.wangup.org/account#my-services)，選擇 **Publish a service**。依照上面的範例填寫。

| 表單欄位 | 範例 |
| --- | --- |
| Website name | `rain-map` |
| Who can visit? | Team |
| Compute host | `up3080` |
| Host port | `61001`（填主機端的連接埠，容器內的 `8080` 不用填） |

按 **Review request** 核對內容，再按 **Request publication** 送出。回到 **My services** 查看結果。發布成功後，就可以把 `https://rain-map.custom.wangup.org/` 分享給研究室成員。

若驗證失敗，請確認容器正在執行、主機 IP 和連接埠對應正確，並檢查 `/` 的回應。修正後按 **Retry verification**。網站撤下後，原名稱仍保留給原申請人。

## 在程式裡取得登入者身分 { #identify-a-signed-in-visitor }

訪客登入後，**Team** 和 **Personal** 網站會在每次請求中收到兩個 HTTP 標頭。用 `X-WangUp-User-ID` 識別同一位成員的資料，用 `X-WangUp-Username` 顯示帳號名稱。Public 網站不會收到這兩個標頭。每位訪客能讀取或編輯哪些資料，由網站自行判斷。

將以下 FastAPI 範例存成 `app.py`。開啟 `/me` 即可查看目前的登入者。Portal 初次檢查 `/` 時沒有訪客身分，程式會回傳 401。

--8<-- "snippets/visitor.md"

每次都從當次請求讀取身分。只有流量確實經過受保護的閘道時，才能信任這兩個標頭。網站容器只掛載必要資料，盡可能設為唯讀。不要掛載登入憑證、SSH agent 或容器引擎的 socket。

**用兩個帳號測試。** 在一般視窗與無痕視窗分別登入不同的研究室帳號。開啟 Team 網站的 `/me`，兩邊應顯示不同的帳號名稱和 UUID。若選 Personal，只有發布者本人能進入。

??? example "在 Team 網站顯示線上玩家"
    將以下程式接在 `app.py` 後面，再用兩個帳號開啟 `/players`。頁面每 5 秒自動更新，只列出正在瀏覽這一頁的人。同一個 UUID 只算一人，超過 20 秒沒更新就會從名單移除。

    --8<-- "snippets/players.md"

    在已安裝 FastAPI 和 Uvicorn 的容器內執行以下指令。名單存在記憶體中，請只啟動一個 worker，重新啟動後名單會清空。

    ```bash
    uvicorn app:app --host 0.0.0.0 --port 8080 --workers 1
    ```

## 撤下網站 { #remove-a-website }

在 [My services](https://lab.wangup.org/account#my-services) 選 **Remove website**，再驗證一次身分。待撤下完成，紀錄會移至 **Publication history**。網址會停止轉送請求，容器則須自行停止。
