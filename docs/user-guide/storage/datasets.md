# Shared datasets

Shared datasets are read-only at `/home/NAS/data` on all four hosts. Save derived products in [your workspace](overview.md#locations).

| Directory | Contents |
| --- | --- |
| `RadarData` and `Nimrod` | Weather radar and UK Met Office radar products |
| `SatelliteData` | Satellite imagery |
| `GaugeData` | Rain gauge records |
| `Projects` | Project collections |
| `_Bronze` and `_Silver` | Raw inputs and standardized products respectively |

## Inspecting a dataset

For NetCDF, use `ncdump -h FILE.nc`. For Zarr, use `xarray.open_zarr(path)`. Check the time zone, accumulation interval, units and missing values before combining products.

For heavy random reads, try [local staging](overview.md#speed). If a collection is missing, ask its owner for the path and access terms. Include a sample filename and date range.
