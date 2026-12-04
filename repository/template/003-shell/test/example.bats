#!/usr/bin/env bats

setup() {
  load test_helper
}

@test "greets the world by default" {
  run example
  assert_success
  assert_output "hello, world"
}

@test "greets a name" {
  run example -n ada
  assert_success
  assert_output "hello, ada"
}

@test "rejects positional arguments" {
  run example extra
  assert_failure 2
  assert_output --partial "usage:"
}
