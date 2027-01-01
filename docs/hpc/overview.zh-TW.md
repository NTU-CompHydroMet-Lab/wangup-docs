# 國網中心高效能運算（HPC） { #hpc-at-nchc }

先在研究室主機開發並驗證小型案例。需要排程運算時，請選計畫可使用的系統，先在單一節點測量記憶體、執行時間和 I/O，再擴大規模。

| 平台 | 提交工作前要確認的事項 |
| --- | --- |
| [Nano4](nano4/overview.md) | H200 或 GB200 的 GPU 型號與 CPU 架構 |
| [Nano5](nano5/overview.md) | GPU 分區、計畫上限與儲存政策 |
| [Forerunner 1](f1/overview.md) | 處理器架構、編譯器與 MPI 環境 |
| [Taiwania 3](twnia3/overview.md) | CPU 分區和執行緒配置 |
| [TWCC](twcc/overview.md) | 服務類型、計畫計費與儲存空間保留期限 |

依序[申請帳號](iservice.md)、[傳輸輸入資料](transfer.md)並[提交小型 Slurm 工作](quickstart.md)。
