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
