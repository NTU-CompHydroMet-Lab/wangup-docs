# Development

This example uses Podman on `up3080` and a project on [Home NAS](../storage/synology.md). Run commands on 3080 unless marked otherwise.

## Set up your workspace

[Connect to 3080](access.md#ssh) and [verify your NAS mount](../storage/overview.md#managing-files) before creating the project.

```bash
nas="/home/NAS/house/$USER-$(id -u)"
cd "$nas" && mkdir -p projects/demo datasets && cd projects/demo
```

??? note "Optional shortcuts on each host"
    **Projects and personal datasets**

    These shortcuts open your own NAS folders on every host. The lab’s read-only datasets stay at `/home/NAS/data`. Skip any shortcut whose name is already in use.

    ```bash
    nas="/home/NAS/house/$USER-$(id -u)"
    ln -sT "$nas/projects" ~/projects
    ln -sT "$nas/datasets" ~/datasets
    ```

    **Agent settings and history**

    Linking `~/.claude` or `~/.codex` lets you resume work across hosts. Use a private directory and check its NAS permissions first. These folders can contain tokens and transcripts. Keep live databases local if you run agents on several hosts at once.

    ```bash
    nas="/home/NAS/house/$USER-$(id -u)"
    mkdir -p -m 700 "$nas/.dotfiles/.claude" "$nas/.dotfiles/.codex"
    ln -sT "$nas/.dotfiles/.claude" ~/.claude
    ln -sT "$nas/.dotfiles/.codex" ~/.codex
    ```

    **App settings**

    Share individual tools under `~/.config` to keep shortcuts and editor settings consistent. Leave machine-specific paths, sockets and caches local. Link only folders you have already set up on the NAS.

    ```bash
    nas="/home/NAS/house/$USER-$(id -u)"
    mkdir -p ~/.config
    test -d "$nas/.dotfiles/.config/nvim" && ln -sT "$nas/.dotfiles/.config/nvim" ~/.config/nvim
    test -d "$nas/.dotfiles/.config/tmux" && ln -sT "$nas/.dotfiles/.config/tmux" ~/.config/tmux
    ```

## VS Code Remote

Select **Remote-SSH → Connect to Host → up3080**. Run the Compose commands below in the remote terminal, then [open the container](#container-alias) in a new window.

## Containers

In the project directory on 3080, check the image tag in [Harbor](../services/harbor.md) and make sure your chosen port is free. The last command should print no listeners.

```bash
podman login registry.lab.wangup.org
ss -H -ltn 'sport = :12345'
```

Create the local cache and SSH host key directories on 3080. Save the example as `compose.yml` in the project directory and set the image tag and port you chose.

```bash
mkdir -p ~/.cache/uv ~/.ssh/container-keys
```

--8<-- "snippets/compose-dev.md"

Other members can reach the published SSH port through the jump host. [Keep private services on loopback](../containers/use-podman.md#interacting-with-a-container) or [publish a shared service](../containers/use-podman.md#sharing-a-service).

Start the container and check the SSH port.

```bash
podman compose up -d
podman compose ps
podman port example-container 22/tcp
```

Use your container name in the last command. You should see the host port you chose. If the container stops or SSH fails, check `podman compose logs dev` on 3080.

### Connect from your laptop { #container-alias }

Use the port you published on 3080 to connect directly to the container.

```bash
ssh -p 12345 up3080
```

To reuse this connection in a terminal, editor or file transfer tool, add an alias to `~/.ssh/config`. Use the same username, key and jump host as in [SSH setup](access.md#ssh).

```sshconfig
Host myproject
    HostName 10.67.20.236
    Port 12345
    User YOUR_UID
    IdentityFile ~/.ssh/WangupServer
    IdentitiesOnly yes
    ForwardAgent no
    ProxyJump wangup-jump
```

```bash
ssh myproject
```

In VS Code, choose **Remote-SSH → Connect to Host → myproject**. Open the same `projects/demo` folder on Home NAS.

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

On the host, use `podman compose stop` and `podman compose start`. Save changes to a mounted folder before recreating the container. [Podman troubleshooting](../containers/use-podman.md#diagnose-a-service)
