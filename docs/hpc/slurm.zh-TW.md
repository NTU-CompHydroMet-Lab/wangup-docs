# Slurm 工作排程 { #slurm-jobs }

先看[提交範例](quickstart.md)，並在平台手冊確認分區、計畫和資源要求。[SBATCH 指令](https://slurm.schedmd.com/sbatch.html)要放在第一行可執行指令之前。指令內的 Shell 變數不會展開。

| 操作 | 指令 |
| --- | --- |
| 查看分區 | `sinfo` |
| 提交工作 | `sbatch -A PROJECT -p PARTITION job.sh` |
| 查看排隊中的工作 | `squeue -j JOB_ID -o "%.18i %.10T %.25R"` |
| 查看已結束的工作步驟 | `sacct -j JOB_ID --format=JobID,State,Elapsed,MaxRSS,ExitCode` |
| 取消自己的工作 | `scancel JOB_ID` |

## 估算資源需求 { #size-the-allocation }

`-N` 指定節點數，`-n` 指定 task 數，`-c` 指定每個 task 的 CPU 數，`-t` 設定時間上限。記憶體與 GPU 請依平台支援的選項申請。多執行緒工作請將 `OMP_NUM_THREADS` 設為每個 task 獲配的 CPU 數。若摘要列沒有記憶體用量，請查看各步驟的紀錄。

## 陣列工作 { #array-jobs }

執行十組獨立工作時，`#SBATCH --array=0-9%2` 讓同時執行的組數最多兩組。用 `"$SLURM_ARRAY_TASK_ID"` 選取輸入，再用 `#SBATCH --output=run-%A_%a.log` 分開記錄各組的輸出。大量測試前先確認平台上限。

## 疑難排解 { #troubleshooting }

等待原因為 `Priority` 或 `Resources` 通常屬正常排隊。若顯示帳號或分區無效，請確認計畫配額和權限。逾時或記憶體不足時，先看紀錄檔與實際用量，再決定是否增加資源。請避免過於頻繁地查詢共用排程系統。
