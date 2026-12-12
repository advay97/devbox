# Tools in the image
| Area | Tools | Source |
| --- | --- | --- |
| Kubernetes | kubectl, helm, kind, k9s, argocd | Official releases |
| Infrastructure | terraform, terragrunt, ansible-core | HashiCorp, Gruntwork, pipx |
| Clouds | gcloud, aws, az (optional) | Google apt repo, AWS installer, Microsoft script |
| Security | trivy | Aqua releases |
| Files and data | jq, yq, unzip | apt, mikefarah release |
| Python | python3, pip, pipx, pylint | apt, pipx |
| Node | node, npm | dev container feature |
| Containers | Docker inside the container | dev container feature |
| Network and debug | nmap, tcpdump, mtr, socat, traceroute, dig, tmux, htop | apt |

Left out on purpose compared with a "kitchen sink" image: PowerShell, OpenShift oc, SSM plugin, Podman, a systemctl replacement. Add them in `install-tools.sh` only when a project needs them.
