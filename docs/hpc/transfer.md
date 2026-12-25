# Transfer data to HPC

Use the transfer endpoint in your system manual. Confirm the supported protocol, destination filesystem, quota and retention policy. The login host and transfer endpoint may share a name but use different ports.

## Stage inputs

From a machine that has both the files and approved access to the transfer endpoint, replace the placeholders with your project details.

```bash
sftp -P PORT HPC_USER@TRANSFER_HOST
```

Use `pwd` and `ls` to confirm the remote location. Change to the assigned project path, then use `put FILE` to upload or `get FILE` to download. On a system supporting rsync over SSH, use this command to resume a directory upload.

```bash
rsync -avP -e "ssh -p PORT" ./inputs/ HPC_USER@TRANSFER_HOST:PROJECT_PATH/inputs/
```

The trailing slash copies the contents. Verify file counts and checksums after transfer. For large research collections, stage the subset covered by your data permissions. Copy results to durable storage before scratch cleanup.
