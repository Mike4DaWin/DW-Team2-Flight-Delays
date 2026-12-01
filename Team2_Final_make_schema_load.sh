#!/bin/sh
# Rebuilds Team2_Final_schema_load.sql from etl/01..08. Run from the repository root after editing any etl script.
set -e
{
cat <<'EOF'
-- Team2_Final_schema_load.sql
-- Team 2: Michael Ford, Seonghyeon Kim
-- Builds and loads the whole warehouse: etl/01 to etl/08 in run order, each with its own checks.
-- Run from Terminal in the repository root, with data/ unzipped:
--   mysql --local-infile=1 -u root -p --table < Team2_Final_schema_load.sql
-- Safe to rerun. Needs MySQL 8.0.14+.

SET GLOBAL local_infile = 1;
EOF
for f in etl/0*.sql; do
  printf '\n\n-- ============================================================\n'
  printf -- '-- %s\n' "$f"
  printf -- '-- ============================================================\n\n'
  cat "$f"
done
} > Team2_Final_schema_load.sql
echo "Team2_Final_schema_load.sql written from: $(ls etl/0*.sql | tr '\n' ' ')"
