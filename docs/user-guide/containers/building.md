# Build a project image

Choose a [base image](lab-images.md) for the target host. Exclude credentials, datasets, results and local environments in `.containerignore`.

## A minimal example

This example expects a Python base containing uv, a lockfile and a standalone `train.py` with its dependencies declared in `pyproject.toml`. Supply the full base reference as `LAB_IMAGE`.

```dockerfile
ARG BASE
FROM ${BASE}
WORKDIR /app
ENV UV_PROJECT_ENVIRONMENT=/opt/venv
ENV PATH="/opt/venv/bin:$PATH"
COPY pyproject.toml uv.lock ./
RUN uv sync --frozen --no-dev --no-install-project
COPY train.py ./
CMD ["python", "train.py"]
```

This example installs dependencies only. For a local package, copy and install its source too. Keep `/opt/venv` outside the project mount.

## Building and pushing

On the compute host, replace `PROJECT/IMAGE:TAG` with a repository you can write to. Use a versioned tag and test the build before pushing.

```bash
target=registry.lab.wangup.org/PROJECT/IMAGE:TAG
podman build --build-arg BASE="${LAB_IMAGE:?Set the base image first}" -t "$target" .
podman run --rm --userns=keep-id --entrypoint python "$target" -c 'import sys; print(sys.executable)'
podman login registry.lab.wangup.org
podman push "$target"
```

Verify the artifact in [Harbor](../services/harbor.md), record the published digest and test a pull from the target platform. Never put registry credentials in build arguments or image layers.
