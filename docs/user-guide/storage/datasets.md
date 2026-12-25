# Shared datasets

The read-only dataset share is mounted at `/home/NAS/data`. [Check the mount](overview.md#managing-files) on the compute host, then inspect the available directories.

```bash
cd /home/NAS/data && ls -A
```

| Directory | Contents |
| --- | --- |
| `RadarData` and `Nimrod` | Weather radar and UK Met Office radar products |
| `SatelliteData` | Satellite imagery |
| `GaugeData` | Rain gauge records |
| `Projects` | Project collections |
| `_Bronze` and `_Silver` | Raw inputs and standardized products respectively |

## Inspecting a dataset

For a NetCDF file, run `ncdump -h FILE.nc` or open it with `xarray.open_dataset(path)`. For Zarr, use `xarray.open_zarr(path)`. Check the coordinate system, time zone, accumulation interval, units and missing values before joining sources.

Record the dataset path, version, time range and preprocessing code. Mount inputs read-only in containers and write derived products in your own project directory. For heavy random reads, test [local staging](overview.md#speed) on a subset first.

If a collection is absent, ask its owner for the approved location and access terms. Include a sample filename and date range.
