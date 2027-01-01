# 公用 DNS 與憑證 { #public-dns-and-certificates }

Cloudflare 代管公用 DNS。核准的網站和 SSH 紀錄以 DNS only 模式指向 Beast。網站的 TLS 連線在 Infra 的 Traefik 終止。DNS-01 驗證透過限縮權限的 Cloudflare 權杖更新 Let's Encrypt 驗證紀錄。

分別核對公用和[內部 DNS](../../admin/infrastructure/dns.md)。若續期失敗，請檢查受影響的主機名稱、權威 DNS 的驗證紀錄、權杖範圍和 Traefik ACME 紀錄。文件及求助訊息不可包含權杖內容或 ACME 儲存檔。
