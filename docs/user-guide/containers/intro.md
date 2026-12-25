# Containers on WangUp

Compute hosts run **rootless Podman** under your lab account. Images and containers are local to each host. Keep project files and checkpoints on a [NAS mount](../storage/overview.md#locations).

## Choose a workflow

=== "Development"

    Use the [lab Compose file](../onboard/development.md#containers) for VS Code and SSH. It maps your lab identity, NAS paths and the container SSH port. Start it in your project directory on the compute host.

    ```bash
    podman compose up -d
    podman compose exec dev bash
    ```

=== "One command"

    To run a tool on shared data, choose a [Harbor image](../services/harbor.md) with the tool installed. This example lists the datasets visible to your account inside a disposable container.

    ```bash
    podman run --rm --userns=keep-id --group-add keep-groups \
      -v /home/NAS/data:/data:ro --entrypoint ls "$LAB_IMAGE" /data
    ```

??? note "How images, containers and registries fit together"
    ![Images, containers and registries](con-relationship.svg)

## Docker vs Podman

When adapting a Docker project, check the [lab Compose settings](lab-images.md#recommended-compose-file) for UID mapping, supplementary groups and GPU access. A container running as root cannot grant you extra NAS permissions.

Before leaving a service unattended, check `loginctl show-user "$USER" -p Linger`. With lingering disabled, the service can stop after your last login ends.

## Reproducibility

Save the [image digest](../services/harbor.md), code revision, lockfile, run options and input versions. For [HPC](../../hpc/containers.md), also check GPU drivers and paths on an allocated node.
