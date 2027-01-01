# Using Podman

Run these commands on the host where you want to work.

## Pulling images

[Choose a registry reference](../services/harbor.md), replacing `PROJECT/IMAGE:TAG`. Check the digest for any reproducible run.

```bash
podman login registry.lab.wangup.org
export LAB_IMAGE=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman pull "$LAB_IMAGE"
podman image inspect "$LAB_IMAGE" --format '{{.Digest}}'
```

## Running an image

=== "One command"

    ```bash
    podman run --rm --userns=keep-id -v "$PWD:/workspace:ro" -w /workspace "$LAB_IMAGE" pwd
    ```

    This mounts the current directory read-only at `/workspace`.

=== "Project service"

    Save [the Compose example](lab-images.md#recommended-compose-file) and run from the project directory.

    ```bash
    podman compose up -d
    podman compose ps
    podman compose exec dev bash
    ```

    `dev` is a service name. With plain `podman exec`, use a container name or ID from `podman ps`.

## Interacting with a container

From your laptop, run `ssh myproject` using the [container alias](../onboard/development.md#container-alias). On 3080, use `podman compose exec dev bash`.

### Keep private services on loopback

For a service listening on `0.0.0.0:8888` inside the container, add `"127.0.0.1:18888:8888"` to the service’s `ports` list in Compose. Keep the existing SSH mapping. Other machines cannot connect directly to this port, but other users on 3080 can. Keep authentication enabled.

Apply the change with `podman compose up -d` on 3080. Open the tunnel on your laptop, then visit `http://127.0.0.1:18888` for an HTTP service.

```bash
ssh -N -L 127.0.0.1:18888:127.0.0.1:18888 up3080
```

### Sharing a service

| Audience | How to connect |
| --- | --- |
| Your tailnet | If Tailscale runs alongside the service, [Tailscale Serve](https://tailscale.com/docs/features/tailscale-serve) can share it with permitted devices without a separate SSH tunnel. |
| Lab network | Change the mapping to `"10.67.20.236:18888:8888"` and rerun `podman compose up -d`. Anyone who can reach that port, including other jump host users, can contact the service. Require authentication and use HTTPS for sensitive data. |
| Website with a lab URL | [Publish a website](publish.md){ #publish-a-website } with Team, Personal or Public access. Team and Personal apps can [identify signed-in visitors with FastAPI](publish.md#identify-a-signed-in-visitor){ #identify-a-signed-in-visitor }. |

## Diagnose a service

| Symptom | On the host |
| --- | --- |
| Container stopped | `podman ps -a` and `podman logs --tail 50 NAME` |
| Missing files | `podman inspect NAME --format '{{json .Mounts}}'` and `podman exec NAME id` |
| Wrong image | Compare the running container image ID with `podman images --no-trunc` |
| GPU missing | Test `nvidia-smi` on the host first, then check `nvidia-ctk cdi list` if available |
| Disk pressure | `podman system df -v` shows image, layer and volume usage |

## Cleanup

Save results to your NAS folder before removing containers. Use `podman compose stop` to pause a project without removing it.
