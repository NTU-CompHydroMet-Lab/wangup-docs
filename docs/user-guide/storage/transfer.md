# Transfer files

Run these commands on your computer after setting up [SSH aliases](../onboard/access.md#ssh). The same jump host handles file transfers. Replace `YOUR_UID` with your lab username even if your laptop account differs.

## A project directory

```bash
ssh up3080 'test -w "/home/NAS/house/$USER" && mkdir -p "/home/NAS/house/$USER/project"'
rsync -avP --dry-run ./project/ up3080:/home/NAS/house/YOUR_UID/project/
rsync -avP ./project/ up3080:/home/NAS/house/YOUR_UID/project/
```

The trailing slash on `./project/` copies its contents. Rerun the last command after interruption. Use `rsync -acn` with the same source and destination to compare file checksums when needed. The NAS path is shared, so one upload is enough for all four hosts.

## Single files

```bash
scp up3080:/home/NAS/house/YOUR_UID/project/result.nc ./
sftp up3080
```

For a graphical SFTP client, choose one that supports OpenSSH `ProxyJump` and select `up3080`. You can also use [DSM](synology.md) in a browser. Verify the remote filesystem before writing large files. Shared datasets are read-only.
