# 執行第一個 Slurm 工作 { #run-a-first-slurm-job }

請使用[獲配資源](iservice.md)所列的帳號名稱、登入節點、計畫帳號和分區。從筆電連線。

```bash
ssh HPC_USER@LOGIN_HOST
```

## 提交小型工作 { #submit-a-small-job }

將腳本存為 `check.sh`，放在計算節點可存取且你有寫入權限的共用目錄。選擇允許單一 CPU task 的分區。若平台要求整個節點或 GPU 配額，請採用該平台的資源申請範例。

```bash
#!/bin/bash
#SBATCH --job-name=wangup-check
#SBATCH --ntasks=1
#SBATCH --cpus-per-task=1
#SBATCH --time=00:05:00
#SBATCH --output=check-%j.log
set -eu
srun hostname
srun uname -m
srun pwd
```

```bash
sbatch -A PROJECT -p PARTITION check.sh
squeue -u "$USER"
```

把回傳的工作 ID 代入 `check-JOB_ID.log`，開啟紀錄檔確認節點、架構與工作目錄。[檢查工作狀態與結束碼](slurm.md)

## 互動式測試 { #interactive-test }

依平台的 `salloc` 範例申請短時間資源。獲配後，若平台支援，執行 `srun --pty bash`。先用 `hostname` 確認所在節點，再測試應用程式。若有分配 GPU，請在工作步驟內執行 `nvidia-smi`。完成後離開該步驟並釋放資源。

接著[傳輸輸入資料](transfer.md)、[測試容器](containers.md)，並調整[工作資源](slurm.md)。
