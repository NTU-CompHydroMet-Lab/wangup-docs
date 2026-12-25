# Development

Use VS Code on your laptop, run Podman on `up3080` and keep the project on the NAS. Run the commands below on 3080 unless marked otherwise.

## Set up your workspace

[Connect to 3080](access.md#ssh) and [verify your NAS mount](../storage/overview.md#managing-files) before creating the project.

```bash
cd "/home/NAS/house/$USER" && mkdir -p projects/demo && cd projects/demo
```

??? note "Optional shortcuts on each host"
    If `~/projects` and `~/datasets` are unused, link them to the shared paths.

    ```bash
    ln -s "/home/NAS/house/$USER/projects" "$HOME/projects"
    ln -s /home/NAS/data "$HOME/datasets"
    ```

## VS Code Remote

Select **Remote-SSH → Connect to Host → up3080**. Run the Compose commands below in the remote terminal, then [open the container](#container-alias) in a new window.

## Containers

In the project directory on 3080, check the image tag in [Harbor](../services/harbor.md) and make sure your chosen port is free. The last command should print no listeners.

```bash
podman login registry.lab.wangup.org
ss -H -ltn 'sport = :12345'
```

Check that the NAS paths are mounted and that `~/.cache/uv` and `~/.ssh/container-keys` exist on the host. Save the following as `compose.yml`. If Harbor lists a different tag, use the one available to your project.

--8<-- "snippets/compose-dev.md"

The published port is reachable by other members via the jump host. [Keep private tools on loopback](../containers/use-podman.md#interacting-with-a-container). Start the container on 3080 and check the SSH port.

```bash
podman compose up -d
podman compose ps
podman port example-container 22/tcp
```

Use your container name in the last command. You should see the host port you chose. If the container stops or SSH fails, check `podman compose logs dev` on 3080.

### Connect from your laptop { #container-alias }

Run `ssh -p 12345 up3080`. To use the same connection in VS Code, add this entry to `~/.ssh/config` on your laptop, using the same lab username and key as in [SSH setup](access.md#ssh).

```sshconfig
Host myproject
    HostName 10.67.20.236
    Port 12345
    User YOUR_UID
    IdentityFile ~/.ssh/WangupServer
    IdentitiesOnly yes
    ProxyJump wangup-jump
```

Choose **Remote-SSH → Connect to Host → myproject**. Open `/home/NAS/house/YOUR_UID/projects/demo`. The container prompt should show the `hostname` from Compose.

??? example "Screenshot placeholder · VS Code Remote-SSH"
    ![VS Code Remote-SSH (placeholder)](../../illustrations/screenshot-placeholder.svg)

    Show the host picker with **up3080** and **myproject** and the remote indicator after opening the container. Crop unrelated hosts and project paths.

??? note "Compose and editor screenshots (outdated)"
    These screenshots show older mounts and SSH settings. Use the paths and jump host above.

    ![IDE Compose (outdated)](con-ide-compose-up.png){ loading=lazy }
    ![Terminal Compose (outdated)](con-term-compose-up.png){ loading=lazy }
    ![IDE SSH (outdated)](con-ide-ssh-con.png){ loading=lazy }
    ![Terminal SSH (outdated)](con-term-ssh-con.png){ loading=lazy }

## Stopping and restarting

Exit the container shell with `exit`. On the host, `podman compose stop` stops the services and `podman compose start` resumes them. Before recreating a service, check that work you need is on a mounted path. See [Podman checks](../containers/use-podman.md).
