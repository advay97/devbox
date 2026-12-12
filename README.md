# devbox

[![build-image](https://github.com/advay97/devbox/actions/workflows/build-image.yml/badge.svg)](https://github.com/advay97/devbox/actions/workflows/build-image.yml)
![license](https://img.shields.io/badge/license-MIT-blue)
![platforms](https://img.shields.io/badge/platforms-linux%2Famd64%20%7C%20linux%2Farm64-informational)

A DevOps workstation packaged as a dev container. Open the repo in VS Code, click "Reopen in Container", and kubectl, Terraform, three cloud CLIs, a Kubernetes-in-Docker tool and a vulnerability scanner are already installed at known versions. The same image is published to GitHub Container Registry, so any other project can use it with a ten line file.

**Live interactive guide: https://advay97.github.io/devbox/** (source: [`docs/index.html`](docs/index.html)). It has a searchable tool list, a generator for your own project's `devcontainer.json`, a fork checklist and the lessons from building this.

## Why it exists

Setting up a DevOps machine by hand takes hours and nobody can repeat it exactly. This repo turns the setup into code. A new laptop, a new teammate or a new project gets the same tools in minutes, and every build writes its tool versions to `/etc/devbox-versions.txt`, so you can always see what you are running.

## What is inside

Version 0.1.0 contains these tools. Versions below were read from the built image.

| Area | Tools |
| --- | --- |
| Kubernetes | kubectl v1.37.4, Helm v4.3.3, kind v0.33.0, k9s v0.60.0, Argo CD CLI v3.6.6 |
| Infrastructure as code | Terraform 1.17.3, Terragrunt v1.2.4, ansible-core 2.21.7 |
| Clouds | Google Cloud CLI 595.0.0, AWS CLI 2.43.7, Azure CLI 2.94.1 (optional) |
| Security | Trivy 0.77.0 |
| Data and files | jq, yq v4.54.3 |
| Languages | Python 3.12.3 with pipx and pylint 4.2.0, Node v26.15.0 |
| Containers | Docker 29.10.1 running inside the container |
| Network and debug | nmap, tcpdump, mtr, socat, traceroute, dig, tmux, htop |

More detail is in [`docs/TOOLS.md`](docs/TOOLS.md).

## Use it as it is

You need VS Code with the Dev Containers extension, and Docker Desktop (or Docker Engine) running.

1. Clone this repo and open the folder in VS Code.
2. Press F1 and run `Dev Containers: Reopen in Container`. The first build takes several minutes.
3. In the container terminal, check the tools: `cat /etc/devbox-versions.txt`

## Use it in another project

Put this at `.devcontainer/devcontainer.json` in any repo:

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

Image tags have no leading `v`. The git tag `v0.1.0` produces the image tag `0.1.0`. Pin a number in real projects. The `latest` tag moves with every release.

## Make your own copy

Fork it, or copy the files into a fresh repo. Then edit `image/install-tools.sh`, build, tag, and the workflow publishes your image to your own registry. The full walkthrough is in [`docs/BUILD_YOUR_OWN.md`](docs/BUILD_YOUR_OWN.md).

## Design choices

- The container user is `vscode`, not root. Docker inside the container comes from the official dev container feature.
- Tools come from their publishers' official releases. kubectl is checksum verified.
- Versions are pinned in `image/install-tools.sh`. Cloud CLIs and Python tools follow whatever is current when you build.
- Downloads retry and give up on stalled connections, and each build logs every URL it fetches.
- No account IDs, hostnames or credentials live in this repo. Cloud logins happen inside a running container and are never committed.

## What has been tested

| Check | Result |
| --- | --- |
| Local build on Windows 11 with Docker Desktop (amd64) | Passed |
| Open in VS Code with Dev Containers, check user, Docker, Node, kubectl, Terraform | Passed |
| GitHub Actions build and push of amd64 and arm64 | Passed |
| Anonymous pull of the published image after `docker logout` | Passed |
| Running the arm64 image on arm64 hardware | Not tested |
| Creating a kind cluster inside the container (`kind create cluster`, node `Ready`) | Passed |
| Using the image from a second project (its dev container opened on this image, tools checked) | Passed |

## Story and lessons

[`docs/STORY.md`](docs/STORY.md) is a short account of how this was built, including what broke and how it was fixed.

## Credits and license

MIT licensed. The idea of a reusable dev container image was inspired by [wheetazlab/ubi-devcontainer](https://github.com/wheetazlab/ubi-devcontainer), reused with the author's permission and written from scratch here. See [`CREDITS.md`](CREDITS.md). Each tool belongs to its own project and license.
