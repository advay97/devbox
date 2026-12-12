# devbox

My own DevOps workstation, packaged as a dev container. Open it in VS Code and every tool I need is already there. I reuse it across projects.

## What is in it
Kubernetes (kubectl, Helm, kind, k9s, ArgoCD CLI), infrastructure (Terraform, Terragrunt, Ansible), the three clouds (gcloud, AWS CLI, Azure CLI), security scanning (Trivy), Docker inside the container, Python, Node, and common network and debug tools. See `docs/TOOLS.md`.

## Use it
1. VS Code with the Dev Containers extension, and Docker Desktop running.
2. Open this folder and choose "Reopen in Container". The first build takes a while.
3. Check: `cat /etc/devbox-versions.txt`

## Use it in another project
See `docs/USING_IN_OTHER_PROJECTS.md`.

## Design choices
- Non-root user, not a privileged container (Docker-in-Docker comes from the official dev container feature).
- Tools come from their publishers' official releases. kubectl is checksum verified.
- Versions can be pinned in `image/install-tools.sh`, and every build records its tool versions in `/etc/devbox-versions.txt`.
- No account IDs, hostnames or credentials in the repo. Cloud logins happen inside the container and are never committed.

## Status
Written but not yet built. The first build is the test. See `CLAUDE.md` for how to fix it step by step.

Credits: structure inspired by wheetazlab/ubi-devcontainer (shared with the author's permission). See `CREDITS.md`.
