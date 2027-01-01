# Nano5 { #nano5 }

[AI-Pilot 手冊](https://man.twcc.ai/@AI-Pilot/manual)列有開放中的 GPU 佇列、各計畫上限、傳輸協定及暫存空間政策。用 `ssh HPC_USER@nano5.nchc.org.tw` 登入。上傳資料前請核對 2222 埠的傳輸服務。

依 GPU 需求和執行時間上限選擇佇列。先申請短時間測試，確認 `srun nvidia-smi`、框架能否偵測裝置，以及能否讀取輸入檔。提交大型工作前，記下每張 GPU 的記憶體需求和儲存檢查點的間隔。[GPU 容器](../containers.md)
