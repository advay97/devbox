# Build your own copy

Two ways to start: fork this repo on GitHub, or create an empty repo and copy these files in. Copying gives you a clean history that is clearly yours. Forking keeps a link to this repo. Both are fine under the MIT license. Keep `LICENSE` and add a line to `CREDITS.md`.

## What you need

- Git and a GitHub account
- Docker Desktop or Docker Engine
- VS Code with the Dev Containers extension (optional, only for opening the repo in a container)

## Steps

1. **Get the files.** Fork or copy the repo, then clone it.
2. **Change the owner.** The workflow publishes to `ghcr.io/<your username>/devbox` automatically, so no edit is needed. Update the README links and `LICENSE` name.
3. **Edit the tool list.** Open `image/install-tools.sh`. Each tool is one small block: pick a version, download, verify if the publisher offers a checksum, install into `/usr/local/bin`, and record the version with `note`. Remove blocks you do not want.
4. **Build and test locally.**
   ```bash
   docker build --progress=plain -t devbox-test image/ 2>&1 | tee build.log
   MSYS_NO_PATHCONV=1 docker run --rm devbox-test cat /etc/devbox-versions.txt
   ```
   `--progress=plain` shows every line of output, which you need when a build fails. `MSYS_NO_PATHCONV=1` only matters in Git Bash on Windows (see `docs/STORY.md`).
5. **Open it as a dev container.** In VS Code, run `Dev Containers: Reopen in Container` and check the tools.
6. **Publish.**
   ```bash
   git tag v0.1.0
   git push origin v0.1.0
   ```
   The workflow builds amd64 and arm64 and pushes to GitHub Container Registry. It takes about 15 to 20 minutes.
7. **Check the package is public.** A package made from a public repo starts public. Confirm with a pull after `docker logout ghcr.io`.
8. **Use it.** Copy the `devcontainer.json` from `docs/USING_IN_OTHER_PROJECTS.md` into any project and change the owner name.

## If you push workflow files from the command line

The GitHub CLI token needs the `workflow` scope, or the push is refused. Fix it with `gh auth refresh -h github.com -s workflow`.

## Keep it honest

Record why each tool is there. An image that grows without reasons becomes the kitchen sink image this repo was meant to avoid.
