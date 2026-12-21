#!/bin/bash
#
# Patch code-server's product.json to enable API proposals for the codeforge extension.
#
# The codeforge extension uses:
#   - defaultChatParticipant
#   - chatParticipantPrivate
#
# These are VS Code proposed APIs that must be enabled in product.json's
# "extensionEnabledApiProposals" field.
#
# linuxserver/code-server stores VS Code files under /app/code-server.
# Node.js is at /app/code-server/lib/node (not in PATH).

set -e

# Find the product.json used by code-server
PRODUCT_JSON=""

for candidate in \
    /app/code-server/lib/vscode/product.json \
    /usr/lib/code-server/lib/vscode/product.json \
    /usr/lib/code-server/product.json \
    /usr/share/code-server/product.json \
    /opt/code-server/lib/vscode/product.json; do
    if [ -f "$candidate" ]; then
        PRODUCT_JSON="$candidate"
        break
    fi
done

if [ -z "$PRODUCT_JSON" ]; then
    # Try to find it dynamically
    PRODUCT_JSON=$(find /app /usr/lib /usr/share /opt -name "product.json" -type f 2>/dev/null | head -1)
fi

if [ -z "$PRODUCT_JSON" ] || [ ! -f "$PRODUCT_JSON" ]; then
    echo "WARNING: Could not find product.json — API proposals may not be enabled"
    echo "The codeforge extension may not fully function without these proposals."
    exit 0
fi

echo "Found product.json at: $PRODUCT_JSON"

# Use the bundled node to patch the JSON safely
NODE_BIN=""
for candidate in \
    /app/code-server/lib/node \
    /usr/bin/node \
    /usr/local/bin/node; do
    if [ -x "$candidate" ]; then
        NODE_BIN="$candidate"
        break
    fi
done

if [ -z "$NODE_BIN" ]; then
    echo "WARNING: Node.js not found — cannot patch product.json"
    exit 0
fi

echo "Using node at: $NODE_BIN"

"$NODE_BIN" -e "
const fs = require('fs');
const path = '$PRODUCT_JSON';
const product = JSON.parse(fs.readFileSync(path, 'utf8'));

// Enable API proposals for the codeforge extension
product.extensionEnabledApiProposals = product.extensionEnabledApiProposals || {};
product.extensionEnabledApiProposals['kortexio.codeforge'] = [
    'defaultChatParticipant',
    'chatParticipantPrivate'
];

// Disable extension signature verification (Code-OSS lacks signing infra)
product.configurationDefaults = product.configurationDefaults || {};
product.configurationDefaults['extensions.verifySignature'] = false;

fs.writeFileSync(path, JSON.stringify(product, null, 2) + '\n', 'utf8');
console.log('Patched product.json: enabled API proposals for kortexio.codeforge');
"