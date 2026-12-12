# Using devbox in another project
Once the image is published (push a tag like `v0.1.0`, the workflow builds it to GitHub Container Registry), a project only needs this file at `.devcontainer/devcontainer.json`:

```json
{
  "name": "my-project",
  "image": "ghcr.io/<your-github-username>/devbox:latest",
  "features": {
    "ghcr.io/devcontainers/features/docker-in-docker:2": {},
    "ghcr.io/devcontainers/features/node:1": {}
  },
  "remoteUser": "vscode"
}
```
The package must be public, or you must be logged in to ghcr.io, for the pull to work.
Per-project extras go in that project's own `postCreateCommand`, not in devbox.
