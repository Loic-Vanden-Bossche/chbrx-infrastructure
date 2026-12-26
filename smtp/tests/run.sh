#!/bin/sh
set -eu
TEST_UID=$(id -u)
TEST_GID=$(id -g)
export TEST_UID TEST_GID
cd "$(dirname "$0")/.."
project="chbrx-smtp-test-$$"
compose() {
  if command -v dev-compose >/dev/null; then
    dev-compose -p "$project" -f tests/compose.yaml "$@"
  else
    docker compose -p "$project" -f tests/compose.yaml "$@"
  fi
}
compose config -q
trap 'compose down -v --timeout 3' EXIT
compose up --abort-on-container-exit --exit-code-from probe
