#!/usr/bin/env bats

# The install path of install.sh against a fixture repo and a throwaway target
# directory. Naming a skill explicitly means APM is never needed or run.
setup() {
  FIXTURE="$BATS_TEST_TMPDIR/repo"
  TARGET="$BATS_TEST_TMPDIR/installed"
  SKILLS="$FIXTURE/plugin/skills"
  mkdir -p "$SKILLS/example" "$TARGET"
  cp "$BATS_TEST_DIRNAME/../install.sh" "$FIXTURE/install.sh"
  printf '# Example\n' > "$SKILLS/example/SKILL.md"
}

@test "links a named skill into the target" {
  run bash "$FIXTURE/install.sh" --target "$TARGET" example
  [ "$status" -eq 0 ]
  [ -L "$TARGET/example" ]
  [ "$(readlink "$TARGET/example")" = "$SKILLS/example" ]
  [[ "$output" == *"1 installed, 0 skipped, 0 backed up"* ]]
}

@test "re-pointing an existing symlink needs no backup" {
  mkdir -p "$BATS_TEST_TMPDIR/old/example"
  ln -s "$BATS_TEST_TMPDIR/old/example" "$TARGET/example"
  run bash "$FIXTURE/install.sh" --target "$TARGET" example
  [ "$status" -eq 0 ]
  [ "$(readlink "$TARGET/example")" = "$SKILLS/example" ]
  [[ "$output" == *"0 backed up"* ]]
  [ -z "$(ls "$TARGET" | grep backup || true)" ]
}

@test "moves a real directory aside to a timestamped backup" {
  mkdir -p "$TARGET/example"
  printf 'mine\n' > "$TARGET/example/notes.txt"
  run bash "$FIXTURE/install.sh" --target "$TARGET" example
  [ "$status" -eq 0 ]
  [ -L "$TARGET/example" ]
  [[ "$output" == *"1 backed up"* ]]
  backup="$(ls -d "$TARGET"/example.backup.* | head -n1)"
  [ "$(cat "$backup/notes.txt")" = "mine" ]
}

@test "--copy installs a real directory, not a link" {
  run bash "$FIXTURE/install.sh" --copy --target "$TARGET" example
  [ "$status" -eq 0 ]
  [ -d "$TARGET/example" ]
  [ ! -L "$TARGET/example" ]
  [ -f "$TARGET/example/SKILL.md" ]
}

@test "--dry-run changes nothing" {
  run bash "$FIXTURE/install.sh" --dry-run --target "$TARGET" example
  [ "$status" -eq 0 ]
  [[ "$output" == *"would symlink: example"* ]]
  [ -z "$(ls -A "$TARGET")" ]
}

@test "an unknown flag exits 2 and installs nothing" {
  run bash "$FIXTURE/install.sh" --bogus --target "$TARGET" example
  [ "$status" -eq 2 ]
  [[ "$output" == *"unknown flag"* ]]
  [ -z "$(ls -A "$TARGET")" ]
}

@test "a skill with no source is skipped, not installed" {
  run bash "$FIXTURE/install.sh" --target "$TARGET" nonexistent
  [[ "$output" == *"skip: nonexistent"* ]]
  [ ! -e "$TARGET/nonexistent" ]
}

@test "rejects a skill name that is a path" {
  run bash "$FIXTURE/install.sh" --target "$TARGET" ../example
  [ "$status" -eq 2 ]
  [[ "$output" == *"invalid skill name"* ]]
  run bash "$FIXTURE/install.sh" --target "$TARGET" plugin/skills/example
  [ "$status" -eq 2 ]
}

@test "a repeated target is installed once" {
  run bash "$FIXTURE/install.sh" --target "$TARGET" --target "$TARGET" example
  [ "$status" -eq 0 ]
  [[ "$output" == *"1 installed, 0 skipped, 0 backed up"* ]]
}

@test "two runs in the same second keep both backups" {
  mkdir -p "$BATS_TEST_TMPDIR/bin"
  printf '#!/bin/sh\necho 20260101-000000\n' > "$BATS_TEST_TMPDIR/bin/date"
  chmod +x "$BATS_TEST_TMPDIR/bin/date"
  mkdir -p "$TARGET/example"; printf 'one\n' > "$TARGET/example/f"
  PATH="$BATS_TEST_TMPDIR/bin:$PATH" run bash "$FIXTURE/install.sh" --copy --target "$TARGET" example
  [ "$status" -eq 0 ]
  printf 'edited\n' > "$TARGET/example/local-edit"
  PATH="$BATS_TEST_TMPDIR/bin:$PATH" run bash "$FIXTURE/install.sh" --copy --target "$TARGET" example
  [ "$status" -eq 0 ]
  [ "$(ls -d "$TARGET"/example.backup.* | wc -l | tr -d ' ')" = "2" ]
}

@test "--copy re-run over an identical copy replaces it without a backup" {
  run bash "$FIXTURE/install.sh" --copy --target "$TARGET" example
  [ "$status" -eq 0 ]
  run bash "$FIXTURE/install.sh" --copy --target "$TARGET" example
  [ "$status" -eq 0 ]
  [[ "$output" != *"backed up existing"* ]]
  run ls -d "$TARGET"/example.backup.*
  [ "$status" -ne 0 ]
  [ -f "$TARGET/example/SKILL.md" ]
}
