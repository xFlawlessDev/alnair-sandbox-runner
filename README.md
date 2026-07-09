# Alnair Sandbox Runner

Standalone GHCR Docker image for Alnair sandbox skill execution.

It is intentionally small enough for default production use while still covering common code-runner needs:

- Python 3 with `pip` and `venv`
- Node.js 26
- Global Node `docx` and `pptxgenjs` packages for Office document generation
- `pandoc`, `markitdown`, `openpyxl`, LibreOffice, Poppler, and DejaVu fonts for document extraction, recalculation, conversion, and preview QA
- `bash`, `coreutils`, `git`, `curl`, `jq`, `unzip`
- `tini` as entrypoint
- Prepared sandbox directories: `/sandbox/package`, `/sandbox/input`, `/sandbox/output`, `/sandbox/work`

Build locally:

```bash
docker build -f Dockerfile -t ghcr.io/xflawlessdev/alnair-sandbox-runner:latest .
```

Use in `alnair.toml`:

```toml
[sandbox]
enabled = true
docker_image = "ghcr.io/xflawlessdev/alnair-sandbox-runner:latest"
allow_image_pull = true
require_pinned_image = false
```

Default install path is intentionally tag-based so users do not need to paste digests.
For production lock-down, pin the published digest instead:

```toml
[sandbox]
docker_image = "ghcr.io/xflawlessdev/alnair-sandbox-runner@sha256:<digest>"
allow_image_pull = false
require_pinned_image = true
```

## Publish to GHCR

This standalone repository publishes to GitHub Container Registry as:

```text
ghcr.io/xflawlessdev/alnair-sandbox-runner
```

GitHub Actions uses the repository `GITHUB_TOKEN`; no registry secrets are required.

Manual release from GitHub Actions:

1. Open **Actions → Sandbox Runner Image**.
2. Run workflow with version tag, e.g. `2026.07.07`.
3. Workflow pushes:
   - `ghcr.io/xflawlessdev/alnair-sandbox-runner:latest`
   - `ghcr.io/xflawlessdev/alnair-sandbox-runner:<version>`
   - `ghcr.io/xflawlessdev/alnair-sandbox-runner:sha-<git-sha>`
4. Copy printed digest only if production pinning is needed.

Local fallback:

```bash
echo "$GITHUB_TOKEN" | docker login ghcr.io -u <github-username> --password-stdin
docker buildx create --use --name alnair-builder 2>/dev/null || docker buildx use alnair-builder
docker buildx build \
  --platform linux/amd64,linux/arm64 \
  -f Dockerfile \
  -t ghcr.io/xflawlessdev/alnair-sandbox-runner:latest \
  -t ghcr.io/xflawlessdev/alnair-sandbox-runner:2026.07.07 \
  --push \
  .
```

Runtime hardening is still enforced by Alnair at container creation time:

- `readonly_rootfs`
- `cap_drop = ["ALL"]`
- `no-new-privileges`
- optional network isolation
- CPU, memory, PID, log, and output caps
- non-root `run_as_user`

Generated files must be written to `/sandbox/output`. Alnair persists those files under
`sandbox.artifact_dir` and returns authenticated download links in the tool result.

Do not add heavy runtimes here. Use separate images for media, browser, OCR, or ML workloads.

## Dependency Policy

Sandbox execution is intentionally offline by default. Skills should not run `npm install`, `pip install`, `apt install`, or network package managers at runtime.

Supported dependency patterns:

- Bake common dependencies into this image.
- Vendor small skill-specific dependencies inside the skill package.
- Create a separate image tag for heavier dependency groups.

For DOCX generation, this image already includes the global Node `docx` package and exports `NODE_PATH=/usr/local/lib/node_modules` so skill scripts can use:

```javascript
const { Document, Packer, Paragraph } = require("docx");
```
