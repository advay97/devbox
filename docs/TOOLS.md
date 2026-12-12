# Tools in the image

Versions are from `/etc/devbox-versions.txt` and tool checks in the 0.1.0 image. Pinned means the version is fixed in `image/install-tools.sh`. Current means it installs whatever is newest at build time.

| Area | Tool | Version | Pinned | Source |
| --- | --- | --- | --- | --- |
| Kubernetes | kubectl | v1.37.4 | yes | dl.k8s.io, checksum verified |
| Kubernetes | helm | v4.3.3 | yes | get.helm.sh |
| Kubernetes | kind | v0.33.0 | yes | GitHub release |
| Kubernetes | k9s | v0.60.0 | yes | GitHub release |
| Kubernetes | argocd CLI | v3.6.6 | yes | GitHub release |
| IaC | terraform | 1.17.3 | yes | releases.hashicorp.com |
| IaC | terragrunt | v1.2.4 | yes | GitHub release |
| IaC | ansible-core | 2.21.7 | no | pipx |
| Clouds | gcloud | 595.0.0 | no | Google apt repository |
| Clouds | aws | 2.43.7 | no | AWS installer |
| Clouds | az (optional) | 2.94.1 | no | Microsoft install script |
| Security | trivy | v0.77.0 | yes | GitHub release |
| Data | yq | v4.54.3 | yes | GitHub release |
| Data | jq | Ubuntu 24.04 package | n/a | apt |
| Python | python3 | 3.12.3 | n/a | Ubuntu 24.04 |
| Python | pylint | 4.2.0 | no | pipx |
| Node | node | v26.15.0 | feature | dev container feature |
| Containers | docker | 29.10.1 | feature | docker-in-docker feature |
| Network | nmap, tcpdump, mtr, socat, traceroute, dig | Ubuntu 24.04 packages | n/a | apt |
| Misc | git, tmux, htop, make, gcc, zip, unzip, curl, wget | Ubuntu 24.04 packages | n/a | apt |

Because a published image is frozen, unpinned tools do not change under you. They only change when someone builds a new image.

## Left out on purpose

PowerShell, OpenShift `oc`, the AWS SSM plugin, Podman and a systemctl replacement. Add them to `install-tools.sh` when a project needs them, and note why.

## Notes

- Azure CLI is optional. Build with `--build-arg INSTALL_AZURE=false` for a smaller image.
- Node and Docker come from dev container features listed in `.devcontainer/devcontainer.json`. They are not part of the published image, so any project using the image must add those two features itself (the example in the README does).
- Tools like tcpdump may need extra container permissions to see network traffic. That has not been tested here.
