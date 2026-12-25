# Choose an image

Open [Harbor](../services/harbor.md) and check the project, available tags, architecture and pull permission. Use the full repository path. A mutable tag such as `latest` may point to a different build next week. Save a digest for published runs.

## Development images

Look for `library/devel` if your project uses the lab base. Check the selected tag for a shell, uv, CUDA libraries and any startup command. Personal images such as `kilin/devel` may include owner-specific tools. Prefer a project-owned build for reproducible work.

```bash
podman image inspect "$LAB_IMAGE" --format '{{.Architecture}} {{.Digest}}'
podman image inspect "$LAB_IMAGE" --format '{{.Config.Entrypoint}} {{.Config.Cmd}}'
```

## Service images

Preserve the service entrypoint. Put persistent database files on a managed volume. Publish only the required address and port. For a single-user notebook, use a [loopback port and an SSH tunnel](use-podman.md#interacting-with-a-container). A published port on a shared host can be reachable by other users.

## Tool images

For single-command tools, bind only the required inputs and an output directory. Check whether the tool is the image entrypoint before appending a command. Record the version and arguments with the output.

## Recommended Compose file

--8<-- "snippets/compose-dev.md"

Run `podman compose config` to check interpolation locally. Keep rendered values private if other services use secrets. See [Development](../onboard/development.md#containers) for startup and [Building images](building.md) to customize the environment.
