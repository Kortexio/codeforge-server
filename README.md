# CodeForge Server

Run the **CodeForge IDE** (Code-OSS + the CodeForge AI extension) in the browser via
[code-server](https://github.com/coder/code-server) (MIT).

The container bundles:
- **code-server** — VS Code served over HTTP/WebSocket, accessible from any browser.
- **codeforge extension** (`kortexio.codeforge`) — the AI agent, chat panel, guardrails,
  oracle and tool contract, pre-installed.
- **product.json patch** — enables the proposed chat APIs the extension needs
  (`defaultChatParticipant`, `chatParticipantPrivate`) and disables extension signature
  verification (Code-OSS has no signing infra).

## Prerequisites

- Docker (20+) and Docker Compose v2.
- The CodeForge extension built as a `.vsix` (see below).

## 1. Build the extension `.vsix`

From the CodeForge repo:

```bash
cd CodeForge
npm run build:extensions          # compiles extensions/codeforge
cd extensions/codeforge
npx @vscode/vsce package --out codeforge.vsix --allow-missing-repository
```

Copy the result into this repo:

```bash
cp extensions/codeforge/codeforge.vsix codeforge-server/extension/codeforge.vsix
```

## 2. Build and run the container

```bash
cd codeforge-server
docker compose up -d --build
```

Open **http://localhost:8080**.

- If you set `PASSWORD` (or `HASHED_PASSWORD`), use it to log in.
- If neither is set, a random password is generated and printed once:

```bash
docker compose logs codeforge-server | grep Password
```

## 3. Open your project

The container opens `/home/coder/project` by default. Mount a host folder there:

```bash
docker compose up -d --build -v ./my-project:/home/coder/project
```

Or edit the `volumes` entry in `docker-compose.yml`.

## Configuration

| Env var | Purpose |
|---------|---------|
| `PASSWORD` | Plain login password (hashed at startup). |
| `HASHED_PASSWORD` | Pre-hashed password (preferred for production). |
| `WORKSPACE` | Folder code-server opens (default `/home/coder/project`). |

## Notes / limits

- code-server is **single-user** by design; this image is for personal/team use behind
  auth, not multi-tenant hosting.
- The extension needs the proposed chat APIs; `scripts/patch-product.sh` enables them.
  Without the patch the AI panel may not register.
- This image uses the **stock code-server VS Code**, not the Code-OSS fork binary. The
  extension is API-compatible; if you need Code-OSS-specific workbench features, build
  against the fork (see `.CodeForge/canvas/codeforge-web-plan.md`, option A).