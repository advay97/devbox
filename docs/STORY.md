# How devbox was built

This is a short, honest log of what was done and what went wrong.

## The goal

One reusable DevOps environment for a hands-on cloud project and the ones after it, owned by me and understood line by line. The starting point was a colleague's public dev container repo, used with his permission as inspiration. I wrote this one from scratch on Ubuntu with a non-root user and recorded versions, and credited his repo.

## The path

1. **Machine setup.** WSL2 and Docker Desktop on a Windows 11 laptop. `hello-world` ran, so Docker worked.
2. **First image build.** Thirteen tools installed in about three and a half minutes. All of them printed a version.
3. **Pinning.** The first build used the newest version of everything. I copied the versions it recorded into `install-tools.sh`, so builds repeat.
4. **Hardening.** Downloads were given retries, a stall limit and a timeout, and each one now logs its URL.
5. **Publishing.** A git tag triggers GitHub Actions, which builds for amd64 and arm64 and pushes to GitHub Container Registry.
6. **Proving it.** The image opened in VS Code as a dev container, and an anonymous pull after `docker logout` worked.

## What went wrong, and the fix

| Problem | Cause | Fix |
| --- | --- | --- |
| `docker run ... cat /etc/devbox-versions.txt` said "No such file" in Git Bash | Git Bash rewrites paths that start with `/` into Windows paths | `MSYS_NO_PATHCONV=1` before the command, or write `//etc/...` |
| A build sat for 15 minutes, then failed with `curl: (28)` | One 53 MB download stalled at 12 MB. The cause was never found, and a rebuild later worked | Retry flags, a speed limit and a timeout on every download |
| Tar errors after a failed download | The download was piped straight into tar, so a retry fed half a file | Save the download to a file, then extract |
| Compact build output hid the real error | Docker's default view collapses output | `docker build --progress=plain ... 2>&1 \| tee build.log` |
| Push rejected for a workflow file | The GitHub CLI token lacked the `workflow` scope | `gh auth refresh -h github.com -s workflow` |
| Pulling `v0.1.0` said "not found" | The tagging step removes the `v`, so the tag is `0.1.0` | Use `0.1.0`, and the docs now say so |
| `wsl --status` complained about WSL1 | A harmless message, since the WSL1 component was off | `wsl --version` showed WSL 2 working |

## What I would do differently

- Pin every tool from the start, including the cloud CLIs.
- Put each big tool in its own Dockerfile step, so one failure does not redo the others.
- Test `kind` inside the container before calling the image proven for Kubernetes work.

## Not done yet

Running the arm64 image on real arm64 hardware is still not done. A kind cluster inside the container and using the image from a second project have both been tested since and passed: `kind create cluster` worked and the node reported `Ready`, and a second project's dev container opened on this image with its tools working.
