This example uses the lab's [development image and Compose file](https://github.com/NTU-CompHydroMet-Lab/containerfiles/tree/main/example) on `up3080`. Choose your own container name and an unused port. For a CPU-only host such as Ripper, omit the GPU `devices` block.

```yaml linenums="1" title="compose.yml"
x-podman:
  in_pod: false
services:
  dev:
    image: registry.lab.wangup.org/kilin/devel:0.20-cuda13.5.0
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
      - ${HOME}:${HOME}                         # User home
      - /home/NAS/data:/home/NAS/data           # wangup NAS data
      - /home/NAS/house:/home/NAS/house         # wangup26 NAS home
      - ${HOME}/.cache/uv:/opt/uv-cache         # (7)!
      - ${HOME}/.ssh/container-keys:/etc/ssh/host_keys #
      - /var/lib/sss/pipes:/var/lib/sss/pipes
      - /var/lib/sss/mc:/var/lib/sss/mc:ro

    command: ["sleep", "infinity"]
    devices:
      - nvidia.com/gpu=all
```

1. Choose a unique name on this host, for example `yourname-dev`.
2. The hostname appears in the container prompt.
3. The init process handles signals and reaps child processes.
4. `keep-id` preserves your numeric UID and GID for shared files.
5. `keep-groups` keeps supplementary groups for devices and shared files.
6. `12345` is the port on the compute host. The image entrypoint starts SSH on port `22` inside the container before running `sleep infinity`.
7. The host's uv cache survives container replacement.

The home bind preserves your project paths. The SSSD mounts let the image look up your account and SSH public keys. The host key directory keeps the container's SSH identity stable. Use a trusted image because it can access your home and any API keys you pass through. Leave optional API keys unset unless needed. Never paste a secret into the file.
