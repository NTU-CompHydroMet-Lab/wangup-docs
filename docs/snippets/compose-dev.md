Use this example on `up3080` with the lab’s [development image](https://github.com/NTU-CompHydroMet-Lab/containerfiles/tree/main/kilin/devel). Choose your own container name and an unused port. On a CPU-only host, omit `devices`.

```yaml linenums="1" title="compose.yml"
x-podman:
  in_pod: false
services:
  dev:
    image: registry.lab.wangup.org/kilin/devel:0.21-cuda13.5.0
    container_name: example-container # (1)!
    hostname: up3080-example-container # (2)!
    init: true # (3)!
    userns_mode: "keep-id" # (4)!
    group_add:
      - keep-groups # (5)!
    working_dir: "${HOME}"
    shm_size: '32g'

    ports:
      - "12345:22" # (6)!

    environment:
      - ANTHROPIC_API_KEY=${ANTHROPIC_API_KEY}
      - OPENAI_API_KEY=${OPENAI_API_KEY}

    volumes:
      - ${HOME}:${HOME}:bind
      - /home/NAS/data:/home/NAS/data:ro
      - /home/NAS/house:/home/NAS/house
      - ${HOME}/.cache/uv:/opt/uv-cache         # (7)!
      - ${HOME}/.ssh/container-keys:/etc/ssh/host_keys
      - /etc/hostname:/run/host-hostname:ro
      - /var/lib/sss/pipes:/var/lib/sss/pipes
      - /var/lib/sss/mc:/var/lib/sss/mc:ro

    command: ["sleep", "infinity"]
    devices:
      - nvidia.com/gpu=all
```

1. Choose a unique name on this host, for example `yourname-dev`.
2. Choose any container hostname. The read-only `/run/host-hostname` mount identifies the compute host for SSH.
3. The init process handles signals and reaps child processes.
4. `keep-id` preserves your numeric UID and GID for shared files.
5. `keep-groups` keeps supplementary groups for devices and shared files.
6. `12345` is the port on the compute host. The image entrypoint starts SSH on port `22` inside the container before running `sleep infinity`.
7. The host's uv cache survives container replacement.

Sign in to the container with the same lab account that started it. You need SSH access to that compute host. When upgrading from 0.20, add the hostname mount and recreate the container after saving files outside mounted volumes. Without a recognized host, the workload runs with SSH disabled.

The [non-recursive home mount](https://github.com/NTU-CompHydroMet-Lab/containerfiles/blob/main/example/home-mount.md) skips nested mounts. The separate NAS mounts keep your project links working. SSSD provides account and SSH key lookups, and `container-keys` preserves the container’s SSH identity.

Use a trusted image. It can read your home directory and any API keys you pass through. Leave optional keys unset unless needed.
