# CLAUDE.md
This repo is my reusable DevOps dev container. It has NOT been built yet.

How to work with me: plain language, no buzzwords, no em dashes. One small step at a time, say how to test it, wait for my OK. Explain what each command does. Be skeptical, check facts, and say when unsure.

First job: get `docker build` working.
1. Run `docker build -t devbox-test image/` and show me the first error, if any.
2. Fix one tool at a time. Do not rewrite the script.
3. When it builds, run the image and check each tool with its version command. Show me the list.
4. Then pin the versions from /etc/devbox-versions.txt into install-tools.sh.
5. Then try the GitHub Actions workflow with a PR, then a tag.

Rules: no account IDs, hostnames, tokens or credentials in this repo. No `curl | sh` from a main branch. Non-root user. Keep the image lean and justify any new tool.
