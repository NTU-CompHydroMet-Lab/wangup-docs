# 傳輸資料到 HPC { #transfer-data-to-hpc }

依平台手冊選擇傳輸節點。確認支援的協定、目的端檔案系統、配額與保留政策。登入與傳輸可能共用主機名稱，但使用不同連接埠。

## 上傳輸入資料 { #stage-inputs }

請在存有檔案且獲准連線到傳輸節點的機器上執行，將範例參數換成自己的計畫資訊。

```bash
sftp -P PORT HPC_USER@TRANSFER_HOST
```

若傳輸節點支援透過 SSH 傳檔，可用 rsync 上傳目錄並在中斷後續傳。

```bash
rsync -avP -e "ssh -p PORT" ./inputs/ HPC_USER@TRANSFER_HOST:PROJECT_PATH/inputs/
```

傳輸後核對檔案，並在平台清理暫存空間前移出成果。
