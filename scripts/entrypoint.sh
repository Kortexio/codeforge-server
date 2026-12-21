#!/bin/bash
#
# Install the codeforge extension if not already present.
# Runs as part of linuxserver/code-server's custom-cont-init.d.
#
# linuxserver/code-server uses code-server CLI at /app/code-server/bin/code-server.

set -e

# The vsix is copied to /tmp/codeforge.vsix by the Dockerfile.
VSIX="/tmp/codeforge.vsix"

if [ ! -f "$VSIX" ]; then
    echo "WARNING: $VSIX not found — skipping extension install"
    exit 0
fi

# Find the code-server CLI
CS_BIN=""
for candidate in \
    /app/code-server/bin/code-server \
    /usr/bin/code-server \
    /usr/local/bin/code-server; do
    if [ -x "$candidate" ]; then
        CS_BIN="$candidate"
        break
    fi
done

if [ -z "$CS_BIN" ]; then
    echo "WARNING: code-server CLI not found — cannot install extension"
    exit 0
fi

echo "Installing codeforge extension using: $CS_BIN"
"$CS_BIN" --install-extension "$VSIX" 2>&1 || \
    echo "WARNING: Extension install failed"

echo "Done."