# Choose an image

Copy the full image path from [Harbor](../services/harbor.md). Record the digest for published runs because tags can change.

## Development images

Check `library/devel` for the lab base. The [development example](../onboard/development.md#containers) uses `kilin/devel` with an SSH entrypoint. Check the selected tag before substituting another image.

```bash
podman image inspect "$LAB_IMAGE" --format '{{.Architecture}} {{.Digest}}'
podman image inspect "$LAB_IMAGE" --format '{{.Config.Entrypoint}} {{.Config.Cmd}}'
```

## Service images

Keep the service entrypoint and mount persistent storage. For a private service, use a [loopback port and SSH tunnel](use-podman.md#interacting-with-a-container). [Sharing options](use-podman.md#sharing-a-service)

## Tool images

Mount `/home/NAS/data` read-only and write results to your project folder. [Run a single command](intro.md#choose-a-workflow)

## Recommended Compose file

--8<-- "snippets/compose-dev.md"

Run `podman compose config` to check interpolation locally. Keep rendered values private if other services use secrets. See [Development](../onboard/development.md#containers) for startup and [Building images](building.md) to customize the environment.
