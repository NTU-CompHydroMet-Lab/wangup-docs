# Harbor registry

Open [Harbor](https://registry.lab.wangup.org/) to find an image for your project.

Choose **Projects → repository → artifact**. On the compute host, replace `PROJECT/IMAGE:TAG` with the selected image.

```bash
podman login registry.lab.wangup.org
export LAB_IMAGE=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman pull "$LAB_IMAGE"
podman image inspect "$LAB_IMAGE" --format '{{.Digest}}'
```

Save the digest with your experiment. To publish, request project write access and follow [Build and push](../containers/building.md#building-and-pushing).

| Error | Check |
| --- | --- |
| Authentication required | Log in from the same host and Unix account used by Podman. |
| Access denied | Confirm project membership and pull or push permission. |
| Manifest unknown | Check the repository path, tag and platform. |
| Certificate error | Check hostname, DNS, system time and CA trust. Keep TLS verification enabled. |
