# Forerunner 1 { #forerunner-1 }

編譯程式或選映像檔前先確認 CPU 架構。x86 登入節點為 `f1-ilgn01.nchc.org.tw` 或 `f1-ilgn02.nchc.org.tw`。用 SFTP 連到 `f1-dtn01.nchc.org.tw` 或 `f1-dtn02.nchc.org.tw` [上傳輸入資料](../transfer.md)。

在獲配的節點執行 `srun uname -m` 核對架構。分散式工作先用平台提供的編譯器與 MPI 模組小規模測試。節點類型、工作路徑和清理政策見 [Forerunner 1 手冊](https://man.twcc.ai/@f1-manual/manual)。
