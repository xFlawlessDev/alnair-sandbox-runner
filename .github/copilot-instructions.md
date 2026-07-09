# Alnair AI Workspace Instructions

## Scope

- This workspace contains a Rust backend monorepo under `crates/` (22 library crates + 1 binary) and a Vue frontend in `frontend/`.
- Keep instructions minimal and task-focused. Prefer linking docs over repeating long implementation details.

## Architecture

- `crates/alnair-core` is the runtime integrator and bootstrap entrypoint.
- `crates/alnair-api` owns Axum routing, middleware, and HTTP/API surface.
- `crates/alnair-auth` owns auth flows, JWT/session logic, and API key behavior.
- `crates/alnair-db` is the persistence foundation (models, repositories, migrations).
- `crates/alnair-rag`, `crates/alnair-jobs`, `crates/alnair-watcher`, `crates/alnair-vision`, `crates/alnair-channels`, `crates/alnair-voice`, `crates/alnair-kb` provide domain services consumed by API/core.
- `crates/alnair-agent-runtime` drives supervisor-worker orchestration, approval gates, memory writeback, and scheduled/inbound runners.
- `crates/alnair-tools` owns tool execution, approval hooks, web tools, scratchpad/todo stores.
- `crates/alnair-paths` centralizes runtime path resolution (ALNAIR_HOME).
- `crates/alnair-channels` owns notification fan-out, inbound routing, gateway sessions, credential encryption.
- Treat cross-crate public exports in crate `src/lib.rs` files as stable contracts unless the task explicitly requires a coordinated API change.

## Build And Test

- Backend default verification loop:
  - `cargo test -p <crate-name>` for crates you modify
  - `cargo test --workspace` before completing backend work
- Run backend locally with `cargo run -p alnair-core`.
- Frontend workflow (run in `frontend/`):
  - `vp install`
  - `vp check`
  - `vp test`
  - `vp build`
  - `vp dev`

## Conventions And Pitfalls

- Configuration comes from `alnair.toml` and can be overridden with `ALNAIR__...` environment variables (double underscore for nesting).
- Preserve API route prefixes `/api/v1/*` and `/v1/*` unless a task explicitly includes API versioning changes.
- Swagger UI path includes trailing slash: `/api/v1/swagger-ui/`.
- Admin bootstrap endpoint is one-time (`POST /api/v1/auth/bootstrap`), so avoid test assumptions that it can be replayed without reset.
- Notification channels fan-out across in-app SSE, Telegram, Discord, Slack, Webhook, WhatsApp. Inbound routing from channels to agent runtime via `alnair-channels`.
- Approval gates suspend risky tool calls (path outside workspace, dangerous tools, network beyond policy) pending human decision via `POST /api/v1/approvals/{id}/resolve`.
- Cron scheduling fires agents on schedule with preflight health probes and backoff on failure. Endpoints under `/api/v1/schedules/`.
- For frontend changes, follow Vite+ workflow conventions in `frontend/CLAUDE.md` (use `vp` wrappers, not direct package-manager commands).

## Reference Docs

- Local backend runbook: [docs/runbooks/local_bootstrap.md](../docs/runbooks/local_bootstrap.md)
- Architecture and crate boundaries: [docs/plans/delegation/00_overview.md](../docs/plans/delegation/00_overview.md)
- Backend crate plans: [docs/plans/delegation](../docs/plans/delegation)
- Feature plans: [docs/plans/features](../docs/plans/features)
- Frontend implementation plans: [docs/plans/delegation/11_frontend_overview.md](../docs/plans/delegation/11_frontend_overview.md) through [docs/plans/delegation/15_frontend_polish.md](../docs/plans/delegation/15_frontend_polish.md)
- Frontend toolchain conventions: [frontend/CLAUDE.md](../frontend/CLAUDE.md)