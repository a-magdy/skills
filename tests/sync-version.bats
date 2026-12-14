#!/usr/bin/env bats

setup() {
  REPO_ROOT="$(cd "$BATS_TEST_DIRNAME/.." && pwd)"
  FIXTURE="$BATS_TEST_TMPDIR/repo"
  mkdir -p "$FIXTURE/scripts"
  cp "$REPO_ROOT/scripts/sync-version.sh" "$FIXTURE/scripts/sync-version.sh"
  printf '1.0.0\n' > "$FIXTURE/VERSION"
  printf '{"version":"0.9.0"}\n' > "$FIXTURE/marketplace.json"
  printf 'version: 1.0.0\n' > "$FIXTURE/apm.yml"
}

@test "check reports JSON version drift without rewriting manifests" {
  before="$(cat "$FIXTURE/marketplace.json")"
  run bash "$FIXTURE/scripts/sync-version.sh" --check
  [ "$status" -eq 1 ]
  [[ "$output" == *"VERSION drift"* ]]
  [ "$(cat "$FIXTURE/marketplace.json")" = "$before" ]
}

@test "check passes when every manifest carries the version" {
  printf '1.0.0\n' > "$FIXTURE/VERSION"
  mkdir -p "$FIXTURE/.claude-plugin" "$FIXTURE/plugin/.claude-plugin"
  printf '{"plugins":[{"name":"p","version":"1.0.0"}]}\n' > "$FIXTURE/marketplace.json"
  cp "$FIXTURE/marketplace.json" "$FIXTURE/.claude-plugin/marketplace.json"
  printf '{"version":"1.0.0"}\n' > "$FIXTURE/plugin/plugin.json"
  cp "$FIXTURE/plugin/plugin.json" "$FIXTURE/plugin/.claude-plugin/plugin.json"
  run bash "$FIXTURE/scripts/sync-version.sh" --check
  [ "$status" -eq 0 ]
}

@test "check fails when a listed manifest is missing" {
  printf '{"plugins":[{"name":"p","version":"1.0.0"}]}\n' > "$FIXTURE/marketplace.json"
  run bash "$FIXTURE/scripts/sync-version.sh" --check
  [ "$status" -eq 1 ]
  [[ "$output" == *"manifest missing"* ]]
}

@test "check fails when plugin.json has no top-level version" {
  mkdir -p "$FIXTURE/plugin"
  printf '{"plugins":[{"name":"p","version":"1.0.0"}]}\n' > "$FIXTURE/marketplace.json"
  printf '{"name":"p"}\n' > "$FIXTURE/plugin/plugin.json"
  run bash "$FIXTURE/scripts/sync-version.sh" --check
  [ "$status" -eq 1 ]
  [[ "$output" == *"plugin/plugin.json: no top-level version"* ]]
}
