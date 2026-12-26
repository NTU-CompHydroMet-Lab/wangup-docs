# Transfer data to HPC

Use the transfer endpoint in your system manual. Confirm the supported protocol, destination filesystem, quota and retention policy. The login host and transfer endpoint may share a name but use different ports.

## Stage inputs

From a machine that has both the files and approved access to the transfer endpoint, replace the placeholders with your project details.

```bash
sftp -P PORT HPC_USER@TRANSFER_HOST
```

For a resumable directory upload, use rsync if the endpoint supports SSH transfers.

```bash
rsync -avP -e "ssh -p PORT" ./inputs/ HPC_USER@TRANSFER_HOST:PROJECT_PATH/inputs/
```

Check the transferred files and move results out of scratch before the site’s cleanup deadline.
