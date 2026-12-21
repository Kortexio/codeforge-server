# syntax=docker/dockerfile:1
#
# CodeForge Server — code-server serving the CodeForge IDE in the browser,
# with the CodeForge AI extension pre-installed.
#
# Base image: linuxserver/code-server (a maintained code-server distribution).
# The CodeForge extension is built from the CodeForge repo and bundled as a .vsix.
#
# Build:
#   1. Build the codeforge extension in the CodeForge repo:
#        cd CodeForge && npm run build:extensions
#        cd extensions/codeforge && npx @vscode/vsce package --out codeforge.vsix
#   2. Copy codeforge.vsix into this repo's extension/ directory.
#   3. docker build -t codeforge-server .
#
# Run:
#   docker run -p 8080:8080 -e PASSWORD=yourpass -v codeforge-data:/config codeforge-server
#
# Or use docker-compose.yml for a full setup with a persisted volume.

FROM linuxserver/code-server:latest

# Switch to root for system-level setup
USER root

# Install build dependencies and tools needed at runtime
RUN apt-get update && apt-get install -y --no-install-recommends \
    git \
    curl \
    ca-certificates \
    build-essential \
    python3 \
    && rm -rf /var/lib/apt/lists/*

# Create the extension directory for code-server
RUN mkdir -p /config/custom-extensions

# Copy the codeforge extension .vsix
COPY extension/codeforge.vsix /tmp/codeforge.vsix

# Patch script: enables API proposals that the codeforge extension needs
COPY scripts/patch-product.sh /custom-cont-init.d/20-patch-product
COPY scripts/entrypoint.sh /custom-cont-init.d/30-install-extension
RUN chmod +x /custom-cont-init.d/20-patch-product /custom-cont-init.d/30-install-extension

# Default config directory
ENV WORKSPACE=/config/workspace
ENV PASSWORD=""
ENV HASHED_PASSWORD=""

# Create default workspace and fix ownership of all config dirs
RUN mkdir -p /config/workspace /config/.local/share/code-server/coder-logs \
    && chown -R abc:abc /config

# linuxserver/code-server listens on 8443 by default.
EXPOSE 8443

# linuxserver/code-server uses its own init; our custom-cont-init.d scripts run first.
# The base image's CMD starts code-server.