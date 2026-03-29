#!/usr/bin/env bash
set -euo pipefail

# Start official Neo4j entrypoint in background.
/startup/docker-entrypoint.sh neo4j &
neo4j_pid=$!

password="${NEO4J_AUTH#*/}"

# Wait for cypher-shell to become available.
until cypher-shell -u neo4j -p "$password" "RETURN 1;" >/dev/null 2>&1; do
  sleep 2
done

# Apply versioned migrations in lexical order.
if [ -d /workspace/cypher/migrations ]; then
  while IFS= read -r migration; do
    [ -n "$migration" ] || continue
    echo "Applying migration: ${migration}"
    cypher-shell -u neo4j -p "$password" -f "$migration"
  done < <(find /workspace/cypher/migrations -maxdepth 1 -type f -name '*.cypher' | sort)
fi

wait "$neo4j_pid"
