# Containers on WangUp

Run Podman on the compute host. Images and containers stay on that host. Put shared work in [your NAS folder](../storage/overview.md#locations).

## Choose a workflow

=== "Development"

    Save the [lab Compose file](../onboard/development.md#containers) in your project directory for VS Code and SSH access.

    ```bash
    podman compose up -d
    podman compose exec dev bash
    ```

=== "One command"

    Set `LAB_IMAGE` to a [Harbor image](../services/harbor.md) with `ls` to list the shared datasets.

    ```bash
    podman run --rm --userns=keep-id --group-add keep-groups \
      -v /home/NAS/data:/data:ro --entrypoint ls "$LAB_IMAGE" /data
    ```

??? note "How images, containers and registries fit together"
    ![Images, containers and registries](con-relationship.svg)

## Docker vs Podman

For a Docker project, copy the [lab Compose settings](lab-images.md#recommended-compose-file) for `keep-id`, `keep-groups`, NAS paths and GPU access.

Before leaving a service unattended, check `loginctl show-user "$USER" -p Linger`. With lingering disabled, the service can stop after your last login ends.

## Reproducibility

Save the [image digest](../services/harbor.md), code revision, lockfile, run options and input versions. For [HPC](../../hpc/containers.md), also check GPU drivers and paths on an allocated node.
