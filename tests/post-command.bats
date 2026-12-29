#!/usr/bin/env bats

setup() {
  load "$BATS_PLUGIN_PATH/load.bash"
  export BUILDKITE_JOB_ID="1"
  export BUILDKITE_PLUGIN_LAUNCH_READINESS_URL="https://example.test"
}

# python3 is stubbed: the check itself is tested at github.com/LaunchYay/launch-readiness

@test "Nothing to mend: annotates and passes" {
  stub python3 "* * * * : echo 'OK    title: 20 characters'"
  stub buildkite-agent "annotate --style success --context launch-readiness-1 : cat"
  run "$PWD/hooks/post-command"
  assert_success
  assert_output --partial "Nothing to mend."
  unstub python3
  unstub buildkite-agent
}

@test "Something to mend: annotates and fails the step" {
  stub python3 "* * * * : echo 'MEND  title: none'; exit 1"
  stub buildkite-agent "annotate --style error --context launch-readiness-1 : cat"
  run "$PWD/hooks/post-command"
  assert_failure 1
  assert_output --partial "MEND  title: none"
  unstub python3
  unstub buildkite-agent
}

@test "fail: false only warns" {
  export BUILDKITE_PLUGIN_LAUNCH_READINESS_FAIL="false"
  stub python3 "* * * * : echo 'MEND  title: none'; exit 1"
  stub buildkite-agent "annotate --style warning --context launch-readiness-1 : cat"
  run "$PWD/hooks/post-command"
  assert_success
  unstub python3
  unstub buildkite-agent
}

@test "What the page says can't put HTML in the annotation" {
  stub python3 "* * * * : echo 'LOOK  title: <img src=x>'"
  stub buildkite-agent "annotate --style success --context launch-readiness-1 : cat"
  run "$PWD/hooks/post-command"
  assert_success
  assert_output --partial "LOOK  title: &lt;img src=x&gt;"
  unstub python3
  unstub buildkite-agent
}

@test "annotate: false leaves the annotation out" {
  export BUILDKITE_PLUGIN_LAUNCH_READINESS_ANNOTATE="false"
  stub python3 "* * * * : echo 'OK    title: 20 characters'"
  run "$PWD/hooks/post-command"
  assert_success
  unstub python3
}

@test "A failed command: the page isn't looked at" {
  export BUILDKITE_COMMAND_EXIT_STATUS="1"
  run "$PWD/hooks/post-command"
  assert_success
  assert_output --partial "isn't looked at"
}
