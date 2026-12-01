#!/bin/bash
# Starts the preinstalled PostgreSQL in a Claude Code cloud environment and creates a
# superuser for root, so `rails db:create` and `psql` work without a password.
# Background services aren't kept in the cached snapshot, so run this every session
# (e.g. from a SessionStart hook), not only in the setup script.

set -euo pipefail

service postgresql start

if [ "$(su postgres -c "psql -tAc \"select 1 from pg_roles where rolname='root'\"")" != "1" ]; then
  su postgres -c "createuser -s root"
fi
