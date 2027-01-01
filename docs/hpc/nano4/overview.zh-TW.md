# Nano4 { #nano4 }

[Nano4 的登入與檔案傳輸](https://man.twcc.ai/@nano4-manual/BydP-_lvZg)使用同一台主機。SFTP 連接埠為 **2222**。

```bash
ssh HPC_USER@nano4.nchc.org.tw
```

```bash
sftp -P 2222 HPC_USER@nano4.nchc.org.tw
```

## 核對處理器架構 { #match-the-architecture }

H200 和登入節點使用 x86-64，GB200 使用 Arm。請在獲配的節點執行 `srun uname -m`，GB200 預期顯示 `aarch64`。編譯原生擴充套件及選擇容器映像檔時，須配合目標架構。節點類型和佇列限制見 [Nano4 手冊](https://man.twcc.ai/@nano4-manual/S1gcaUewbe)。

確認 `/home` 與 `/work` 的配額和保留期限。擴大規模前，先用預定的映像檔和少量資料測試單張 GPU。[Slurm 工作排程](../slurm.md)
