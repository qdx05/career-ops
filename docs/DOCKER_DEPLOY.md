# Deploy the Career-Ops Web container

This deployment runs the experimental Career-Ops Web UI from an immutable GHCR image. The application checkout is part of the image; candidate data lives in a separate persistent Docker volume.

## Image

`ghcr.io/qdx05/career-ops-web:latest`

The GitHub Actions workflow `.github/workflows/container-web.yml` builds and publishes the image on pushes to `main`, and can also be run manually from the Actions tab. Builds target `linux/amd64`.

## Deploy with Coolify

1. Wait for **Build and publish Career-Ops Web** to finish successfully in GitHub Actions.
2. Confirm the package `career-ops-web` is readable by your VPS. For unauthenticated pulls, set the GHCR package visibility to Public. Otherwise configure a registry credential with `read:packages` in Coolify.
3. Create a Docker Compose resource in Coolify and use `docker-compose.web.yml` from this repository.
4. Set the service's public domain to `https://career.vmmo.tech` and its internal exposed port to `3000`. Let Coolify/Traefik handle TLS and routing; do not publish port 3000 publicly.
5. Before the first deployment, create the host workspace folder and grant it to the container's `pwuser` (UID 1000): `sudo mkdir -p /data/apps/career-ops/workspace && sudo chown -R 1000:1000 /data/apps/career-ops/workspace && sudo chmod 700 /data/apps/career-ops/workspace`. The Compose file bind-mounts this folder from the VPS data disk. It stores the candidate profile, CV, tracker, reports, generated documents and settings across container replacement.
6. Put the hostname in `CAREER_OPS_WEB_ALLOWED_HOSTS` (the Compose default is `career.vmmo.tech`). It must match the hostname used by the reverse proxy.

## Required access protection

The Web UI is alpha and does not provide its own login. Its APIs can launch local CLI processes and read or modify workspace files. **Do not expose this service to the public Internet without an authentication layer.** Put Cloudflare Access (or an equivalent identity-aware access gateway) in front of `career.vmmo.tech`. HTTPS alone is not authentication.

Keep `CAREER_OPS_ALLOWED_ORIGINS` unset unless a separately reviewed browser client specifically requires it.

## AI CLI requirement

The image provides the Web UI, core Career-Ops scripts, Node dependencies and Playwright Chromium for PDF rendering. It does **not** install or authenticate a model-provider CLI. The dashboard can display local data without one; AI-assisted operations that invoke Claude Code, Codex, Gemini CLI, OpenCode, Qwen, or another supported CLI require that executable and its credentials to be installed/configured in the runtime environment. Do not bake personal tokens into this image or Git.

## Workspace and backups

All user data is under `/data/workspace` inside the container and `/data/apps/career-ops/workspace` on the VPS. Back up that host directory regularly. Never commit `cv.md`, `config/profile.yml`, `data/`, `reports/`, or generated application documents. Replacing the image should not replace the volume.
