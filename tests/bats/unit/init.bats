#!/usr/bin/env bats
#
# Unit Tests — scripts/init.sh
# Runs the script on a copy of the template, without Docker (INIT_INSTALL=0).
#

load '../helpers/test_helper'

setup() {
  setup_test_env
  WORK="$(mktemp -d)"
  rsync -a --exclude .git --exclude vendor "${PROJECT_ROOT}/" "${WORK}/"
}

teardown() {
  rm -rf "${WORK}"
  teardown_test_env
}

# The lines that the governance stub of laravel-dev-tools leaves to fill.
write_security_stub() {
  local desk="TODO: add your project service desk email"
  local scope="TODO: describe what this package interacts with"

  {
    echo "| **GitLab Issues** | Non-sensitive issues. | [Open Issue][issues] |"
    echo "| **Service Desk** | Preferred channel. | \`${desk}\` |"
    echo "| **Email** | Other contact. | \`security@example.org\` |"
    echo
    echo "<!-- ${scope} (filesystem, network, shell, etc.) -->"
  } >"${WORK}/SECURITY.md"
}

@test "init.sh replaces every placeholder" {
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    run bash scripts/init.sh
  [ "$status" -eq 0 ]

  run grep -rIn '{{[A-Z_]*}}' . --exclude-dir=.git
  [ "$status" -ne 0 ]
  assert_file_contains composer.json '"name": "zairakai/laravel-feature"'
  assert_file_contains composer.json 'Zairakai\\LaravelFeature\\'
  assert_file_contains README.md '# zairakai/laravel-feature'
  run grep -q 'template:start' README.md
  [ "$status" -ne 0 ]
}

@test "init.sh names the service provider after its class" {
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    run bash scripts/init.sh
  [ "$status" -eq 0 ]

  [ ! -e src/ServiceProvider.php ]
  assert_file_contains src/LaravelFeatureServiceProvider.php \
    'class LaravelFeatureServiceProvider'
  assert_file_exists config/laravel-feature.php
}

@test "init.sh takes the PHP name that is given" {
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_NAME=Feature \
    PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 run bash scripts/init.sh
  [ "$status" -eq 0 ]

  assert_file_exists src/FeatureServiceProvider.php
}

@test "init.sh fills the TODO lines of the published SECURITY.md" {
  write_security_stub
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    SERVICE_DESK_TOKEN="contact+laravel-feature@incoming.gitlab.com" \
    run bash scripts/init.sh
  [ "$status" -eq 0 ]

  run grep -q 'TODO' SECURITY.md
  [ "$status" -ne 0 ]
  assert_file_contains SECURITY.md 'contact+laravel-feature@incoming.gitlab.com'
  assert_file_contains SECURITY.md '`zairakai/laravel-feature`: Does X'
}

@test "init.sh removes the Service Desk row when none is given" {
  write_security_stub
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    run bash scripts/init.sh
  [ "$status" -eq 0 ]

  run grep -q 'Service Desk' SECURITY.md
  [ "$status" -ne 0 ]
}

@test "init.sh removes itself and the tests of the template" {
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    run bash scripts/init.sh
  [ "$status" -eq 0 ]
  [ ! -e scripts ]
  [ ! -e tests/bats ]
}

@test "init.sh leaves the test folders that phpunit and phpstan read" {
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    run bash scripts/init.sh
  [ "$status" -eq 0 ]
  assert_file_exists tests/Unit/.gitkeep
  assert_file_exists tests/Feature/.gitkeep
}

@test "init.sh refuses a slug that is not kebab-case" {
  cd "${WORK}"
  PACKAGE_SLUG=LaravelFeature PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 \
    run bash scripts/init.sh
  [ "$status" -ne 0 ]
}

@test "init.sh refuses a PHP name that is not CamelCase" {
  cd "${WORK}"
  PACKAGE_SLUG=laravel-feature PACKAGE_NAME=laravel_feature \
    PACKAGE_DESCRIPTION="Does X" INIT_INSTALL=0 run bash scripts/init.sh
  [ "$status" -ne 0 ]
}
