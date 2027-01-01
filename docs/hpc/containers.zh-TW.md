# 在 HPC 上使用容器 { #containers-on-hpc }

確認平台支援 Apptainer 或 Singularity，並查明模組名稱、處理器架構、可寫入的快取空間與允許的映像檔來源。叢集上可能無法掛載研究室 NAS 或解析內部映像檔倉庫的網域。

## 準備映像檔 { #prepare-an-image }

若平台允許，在架構相容的建置主機執行 [Apptainer pull](https://apptainer.org/docs/user/latest/cli/apptainer_pull.html)，將範例路徑換成已測試的版本。下載私人映像檔需先取得倉庫權限。請勿將憑證寫入映像檔網址或工作腳本。

```bash
apptainer pull project.sif docker://REGISTRY/PROJECT/IMAGE:TAG
sha256sum project.sif
```

記下 OCI 摘要與 SIF 檢查碼。[將 SIF 傳到叢集](transfer.md)後再核對一次。提交大型工作前，先確認 CPU 架構和 GPU 驅動程式相容。

## 在 Slurm 工作中執行 { #inside-a-slurm-job }

在獲配的工作目錄準備可讀取的 `inputs` 和可寫入的 `results` 資料夾，先測試掛載。

```bash
srun apptainer exec --bind "$PWD/inputs:/inputs:ro,$PWD/results:/results" project.sif ls /inputs
```

核對檔案後，將 `ls /inputs` 換成實際程式。若獲配支援的 NVIDIA GPU，請在 Apptainer 加上 `--nv`，並用實際框架確認可見的裝置數量。
