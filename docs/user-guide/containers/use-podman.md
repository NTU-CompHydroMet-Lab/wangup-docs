# Using Podman

Run Podman on the compute host under your lab username. Containers and pulled images belong to that user on that machine.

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

    Expect `/workspace`. Changes in the disposable container layer disappear on exit.

=== "Project service"

    Save [the Compose example](lab-images.md#recommended-compose-file) and run from the project directory.

    ```bash
    podman compose up -d
    podman compose ps
    podman compose exec dev bash
    ```

    `dev` is a service name. With plain `podman exec`, use a container name or ID from `podman ps`.

## Interacting with a container

From your laptop, use [the container SSH alias](../onboard/development.md#container-alias) in VS Code or run `ssh myproject`. From the host, `podman compose exec dev bash` opens a shell in the same container.

For a local web tool, bind a free **host loopback** port, for example `127.0.0.1:18888:8888`. The application inside the container must listen on the container interface and require authentication. From your **laptop**, use `ssh -N -L 127.0.0.1:18888:127.0.0.1:18888 up3080` if the compute host permits forwarding. Open `http://127.0.0.1:18888` locally. The final SSH session terminates on the compute host.

## Diagnose a service

| Symptom | On the host |
| --- | --- |
| Container stopped | `podman ps -a` and `podman logs --tail 50 NAME` |
| Missing files | `podman inspect NAME --format '{{json .Mounts}}'` and `podman exec NAME id` |
| Wrong image | Compare the running container image ID with `podman images --no-trunc` |
| GPU missing | Test `nvidia-smi` on the host first, then check `nvidia-ctk cdi list` if available |
| Disk pressure | `podman system df -v` shows image, layer and volume usage |

## Cleanup

Save required files to mounted storage. Stop the project with `podman compose stop`. Remove only containers and images you have identified. Inspect named volumes individually before retiring their data.
