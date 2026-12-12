# Using devbox in another project

Once the image is published, a project needs one file at `.devcontainer/devcontainer.json`:

```json
{
  "name": "my-project",
  "image": "ghcr.io/advay97/devbox:0.1.0",
  "features": {
    "ghcr.io/devcontainers/features/docker-in-docker:2": {},
    "ghcr.io/devcontainers/features/node:1": {}
  },
  "remoteUser": "vscode"
}
```

Replace `advay97` with your own GitHub username if you built your own copy.

## Things to know

- **Tags have no `v`.** The git tag `v0.1.0` becomes the image tag `0.1.0`.
- **Pin a number.** `latest` moves when a new version is released. A pinned tag never changes.
- **Docker and Node are features, not part of the image.** Keep both feature lines in every project that needs them. Docker-in-Docker is what lets `kind` run a Kubernetes cluster inside the container.
- **The package must be public**, or you must be logged in to ghcr.io, for the pull to work.
- **Per-project extras** go in that project's own `postCreateCommand`, not in devbox.
- **Extensions** are set per project under `customizations.vscode.extensions`. See this repo's own `.devcontainer/devcontainer.json` for a starting list.

## Using it in GitHub Actions

Not tested yet. In principle a workflow job can run inside the image with `container: ghcr.io/advay97/devbox:0.1.0`, so CI and your laptop use the same tools.
