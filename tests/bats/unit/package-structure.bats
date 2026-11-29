#!/usr/bin/env bats
#
# Unit Tests — Package Structure
# Verifies required files are present and package is correctly configured.
#

load '../helpers/test_helper'

setup() {
  setup_test_env
}

teardown() {
  teardown_test_env
}

# composer.json
# ================

@test "composer.json exists" {
  assert_file_exists "${PROJECT_ROOT}/composer.json"
}

@test "composer.json has library type" {
  assert_file_contains "${PROJECT_ROOT}/composer.json" '"type": "library"'
}

@test "composer.json requires php ^8.4" {
  assert_file_contains "${PROJECT_ROOT}/composer.json" '"php": "^8.4"'
}

@test "composer.json requires laravel-dev-tools" {
  assert_file_contains "${PROJECT_ROOT}/composer.json" \
    '"zairakai/laravel-dev-tools"'
}

@test "composer.json has the scripts that start the setup" {
  assert_file_contains "${PROJECT_ROOT}/composer.json" '"post-install-cmd"'
  assert_file_contains "${PROJECT_ROOT}/composer.json" '"setup-dev-tools"'
}

# The Makefile, .editorconfig, .gitlab-ci.yml, the governance files, the configs
# (phpstan, phpunit, pint, phpinsights, rector) and the other Composer scripts
# are published by zairakai/laravel-dev-tools.

# Source
# ================

@test "src/ directory exists" {
  assert_dir_exists "${PROJECT_ROOT}/src"
}

@test "src/ServiceProvider.php exists" {
  assert_file_exists "${PROJECT_ROOT}/src/ServiceProvider.php"
}
