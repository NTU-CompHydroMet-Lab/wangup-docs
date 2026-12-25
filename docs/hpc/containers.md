# Containers on HPC

Confirm the system supports Apptainer or Singularity and check the module name, architecture, writable cache space and permitted image sources. Lab NAS mounts and internal registry DNS may be unavailable on the cluster.

## Prepare an image

Where permitted, use [Apptainer pull](https://apptainer.org/docs/user/latest/cli/apptainer_pull.html) on a compatible build host. Replace the image reference with a tested artifact. Private images require authorized registry access. Keep credentials out of image URLs and job scripts.

```bash
apptainer pull project.sif docker://REGISTRY/PROJECT/IMAGE:TAG
sha256sum project.sif
```

Record the OCI digest and SIF checksum. [Transfer the SIF](transfer.md) to the cluster and check the checksum again. Verify CPU architecture and GPU driver compatibility before submitting a large job.

## Inside a Slurm job

From the allocated job directory with a readable `inputs` folder and a writable `results` folder, test the mounts first.

```bash
srun apptainer exec --bind "$PWD/inputs:/inputs:ro,$PWD/results:/results" project.sif ls /inputs
```

Replace `ls /inputs` with the program after checking the files. Add `--nv` to Apptainer for a supported NVIDIA allocation. Test the actual framework and its device count.
