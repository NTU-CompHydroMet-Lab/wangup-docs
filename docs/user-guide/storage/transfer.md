# Transfer files

Run these commands on your laptop after [setting up SSH](../onboard/access.md#ssh). Ask 3080 for your [Home NAS path](overview.md#locations) once per terminal session.

```bash
nas=$(ssh up3080 'cd "/home/NAS/house/$USER-$(id -u)" && pwd -P')
```

## A project directory

```bash
rsync -avP --dry-run ./project/ "up3080:${nas:?}/project/"
rsync -avP ./project/ "up3080:${nas:?}/project/"
```

One upload covers all four hosts. Rerun the last command to resume a transfer.

## Single files

```bash
scp "up3080:${nas:?}/project/result.nc" ./
sftp up3080
```

For graphical SFTP, select `up3080` in a client that supports `ProxyJump`. For browser uploads, open [DSM over VPN](synology.md).
