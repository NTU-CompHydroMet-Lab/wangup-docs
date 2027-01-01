# Taiwania 3 { #taiwania-3 }

依 [Taiwania 3 手冊](https://man.twcc.ai/@TWCC-III-manual/H1bEXeGcu)選用 Intel 或 AMD 環境與相容的軟體模組。

| 用途 | 主機 |
| --- | --- |
| Intel 登入 | `twnia3.nchc.org.tw` |
| AMD 登入 | `twnia3a.nchc.org.tw` |
| 檔案傳輸 | `t3-x1.nchc.org.tw` 或 `t3-x2.nchc.org.tw` |

先[申請少量資源](../quickstart.md)，用 `srun -n 1 lscpu` 查看 CPU 拓樸。多執行緒工作先用一個 task，將執行緒數設為每個 task 獲配的 CPU 數。用具代表性的輸入測試效能後再擴大規模。確認暫存檔保留期限，並匯出重要成果。
