# 共用資料集 { #shared-datasets }

四台主機的 `/home/NAS/data` 都以唯讀方式掛載共用資料集。衍生資料請存到[自己的工作目錄](overview.md#locations)。

| 目錄 | 內容 |
| --- | --- |
| `RadarData`、`Nimrod` | 氣象雷達與英國氣象局雷達產品 |
| `SatelliteData` | 衛星影像 |
| `GaugeData` | 雨量站觀測紀錄 |
| `Projects` | 各研究計畫的資料 |
| `_Bronze`、`_Silver` | 分別存放原始資料與標準化產品 |

## 檢查資料集 { #inspecting-a-dataset }

NetCDF 可用 `ncdump -h FILE.nc` 查看檔頭，Zarr 可用 `xarray.open_zarr(path)` 開啟。合併產品前，先確認時區、累積時間、單位與缺值定義。

大量隨機讀取時，可先[將部分資料暫存到本機](overview.md#speed)。若找不到資料集，請提供檔名範例及日期範圍，向負責人確認路徑和使用條件。
