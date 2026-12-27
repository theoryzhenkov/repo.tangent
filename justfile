default:
    @just --list

# Create .env and approve .envrc, after cloning
setup:
    [ -f .env ] || cp .env.example .env
    direnv allow .

install:
    bun install --frozen-lockfile

dev: install
    bun run dev

migrate: install
    bun run db:migrate:run

# Test against a Postgres that lives only for this run
test *args: install
    #!/usr/bin/env bash
    set -euo pipefail
    dir=$(mktemp -d /tmp/tangent-pg.XXXXXX)
    trap 'pg_ctl --pgdata "$dir/data" --mode immediate stop >/dev/null; rm -rf "$dir"' EXIT
    initdb --pgdata "$dir/data" --username tangent --auth trust --no-sync >/dev/null
    pg_ctl --pgdata "$dir/data" --log "$dir/log" --wait \
        --options "-c listen_addresses=127.0.0.1 -c port=5434 -c unix_socket_directories=$dir" start >/dev/null
    export DATABASE_URL=postgres://tangent@127.0.0.1:5434/postgres
    export TEST_DATABASE_URL=$DATABASE_URL
    bun run db:migrate
    bun test {{ args }}

check: install && test
    nixfmt --check flake.nix
    bun run typecheck
