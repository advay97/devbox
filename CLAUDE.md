# CLAUDE.md

This repo is my reusable DevOps dev container. Version 0.1.0 is built, tested and published to ghcr.io/advay97/devbox (tag `0.1.0`, no `v`).

How to work with me: plain language, no buzzwords, no em dashes. One small step at a time, say how to test it, wait for my OK. Explain what each command does. Be skeptical, check facts, and say when unsure.

Rules:
- No account IDs, hostnames, tokens or credentials in this repo.
- No `curl | sh` from a main branch.
- Non-root user.
- Pin versions. Every tool gets a recorded version in `/etc/devbox-versions.txt`.
- Download to a file, then extract, so retries restart cleanly.
- Keep the image lean and justify any new tool in `docs/TOOLS.md`.

Known gaps:
- gcloud, aws, az, ansible-core and pylint are not pinned.
- The arm64 image has been built but never run.
- kind has not been tried inside the container.

To release a change: edit `image/`, build locally with `docker build --progress=plain -t devbox-test image/`, check `/etc/devbox-versions.txt`, then tag `vX.Y.Z` and push the tag.
