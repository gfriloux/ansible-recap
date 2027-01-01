#!/usr/bin/env bats

setup() {
  export PATH="$BATS_TEST_DIRNAME/..:$PATH"
}

@test "no argument prints usage, exit 2" {
  run ansible-recap
  [ "$status" -eq 2 ]
  [[ $output == *Usage* ]]
}

@test "unreadable file, exit 2" {
  run ansible-recap /nonexistent.json
  [ "$status" -eq 2 ]
}

@test "invalid JSON, exit 2" {
  run ansible-recap "$BATS_TEST_DIRNAME/../README.md"
  [ "$status" -eq 2 ]
}

@test "clean run is silent, exit 0" {
  run ansible-recap "$BATS_TEST_DIRNAME/clean.json"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "problems are reported, exit 1" {
  run ansible-recap "$BATS_TEST_DIRNAME/failed.json"
  [ "$status" -eq 1 ]
  [[ $output == *boom* ]]
  [[ $output == *"no ssh"* ]]
}

@test "--plain prints markdown without glow" {
  run ansible-recap --plain "$BATS_TEST_DIRNAME/failed.json"
  [ "$status" -eq 1 ]
  [[ $output == *"| Status | Host |"* ]]
}

@test "reads stdin with -" {
  run bash -c 'ansible-recap --plain - < "$1"' _ "$BATS_TEST_DIRNAME/failed.json"
  [ "$status" -eq 1 ]
  [[ $output == *boom* ]]
}

@test "loop: failing and changed items are listed" {
  run ansible-recap --plain "$BATS_TEST_DIRNAME/loop.json"
  [ "$status" -eq 1 ]
  [[ $output == *"• b"* ]]
  [[ $output == *"• a: bad a"* ]]
  [[ $output == *"• b: bad b"* ]]
}

@test "ignore_errors only: silent, exit 0" {
  run ansible-recap --plain "$BATS_TEST_DIRNAME/ignored.json"
  [ "$status" -eq 0 ]
  [ -z "$output" ]
}

@test "ignored failure is labelled when the host has other changes" {
  run bash -c 'jq ".stats.localhost.changed=1" "$1" | ansible-recap --plain -' _ "$BATS_TEST_DIRNAME/ignored.json"
  [ "$status" -eq 1 ]
  [[ $output == *"failed, ignored"* ]]
}

@test "several plays and skipped tasks" {
  run ansible-recap --plain "$BATS_TEST_DIRNAME/multiplay.json"
  [ "$status" -eq 1 ]
  [[ $output == *"task: changes on h1 only"* ]]
  [[ $output == *"task: second play fail"* ]]
  [[ $output == *"nope"* ]]
  [[ $output != *"skipped one"* ]]
}

@test "falls back to plain output without glow" {
  run env PATH="$(dirname "$(command -v jq)"):$(dirname "$(command -v bash)"):$(dirname "$(command -v cat)")" \
    "$BATS_TEST_DIRNAME/../ansible-recap" "$BATS_TEST_DIRNAME/failed.json"
  [ "$status" -eq 1 ]
  [[ $output == *"| Status | Host |"* ]]
}
