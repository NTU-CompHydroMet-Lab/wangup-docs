# Harbor registry

Use [Harbor](https://registry.lab.wangup.org/) to browse the projects your account can access. The CLI uses the same hostname without `https://`. A login grants only your assigned project permissions.

1. Choose **Projects → repository → artifact**. Copy a pull command or an immutable digest.
2. On each compute host, run `podman login registry.lab.wangup.org` at an interactive terminal.
3. Pull the selected reference. For a published experiment, record the digest with the code revision and lockfile.

```bash
export LAB_IMAGE=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman pull "$LAB_IMAGE"
podman image inspect "$LAB_IMAGE" --format '{{.Digest}}'
```

Replace `PROJECT/IMAGE:TAG` with your selection. To publish, request write access to the target project and follow [Build and push](../containers/building.md#building-and-pushing).

| Error | Check |
| --- | --- |
| Authentication required | Log in from the same host and Unix account used by Podman. |
| Access denied | Confirm project membership and pull or push permission. |
| Manifest unknown | Check the repository path, tag and platform. |
| Certificate error | Check hostname, DNS, system time and CA trust. Keep TLS verification enabled. |
