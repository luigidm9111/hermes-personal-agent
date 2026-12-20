#!/usr/bin/env bash
# Backup that is only "done" once its hash is verified.
set -euo pipefail
SRC="$HOME/agent-data"; OUT="/backups/agent-$(date +%F).tar.gz"
tar -czf "$OUT" -C "$SRC" .
sha256sum "$OUT" > "$OUT.sha256"
sha256sum -c "$OUT.sha256"          # fail loudly if the archive is corrupt
tar -tzf "$OUT" >/dev/null          # archive must also be readable
echo "backup verified: $OUT"
