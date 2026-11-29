#!/usr/bin/env bash
#
# Turns this template into a new package: asks for the package details,
# replaces the {{PLACEHOLDERS}}, installs the dependencies, publishes the files
# that zairakai/laravel-dev-tools provides (configs, CI, governance, git
# hooks), formats them (make quality-fix), then removes itself and the tests of
# the template.
#
# Interactive:      bash scripts/init.sh
# Non interactive:  PACKAGE_SLUG=laravel-feature PACKAGE_DESCRIPTION="Does X" \
#                     INIT_INSTALL=1 bash scripts/init.sh
#
# Variables:
#   PACKAGE_SLUG, PACKAGE_DESCRIPTION  required
#   PACKAGE_NAME                       the PHP name, CamelCase (derived from
#                                      the slug when unset)
#   SERVICE_DESK_TOKEN                 optional, the GitLab Service Desk address
#   INIT_INSTALL=1|0                   install and publish (asked when unset;
#                                      without a terminal the default is 0)
#   INIT_QUALITY=1|0                   run make quality at the end (same rule)
#   PHP_IMAGE                          image used for composer and make
#                                      (default zairakai/php:latest-dev)

set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
PHP_IMAGE="${PHP_IMAGE:-zairakai/php:latest-dev}"
DEV_TOOLS_SETUP="vendor/zairakai/laravel-dev-tools/scripts/setup-package.sh"

# HELPERS
# ================
die() {
  echo "init: $1" >&2
  exit 1
}

# Asks for a variable unless it is already set in the environment.
ask() {
  local name="$1" label="$2" default="${3:-}" answer

  if [[ -n "${!name:-}" ]]; then
    return 0
  fi

  # Without a terminal there is nobody to ask: the default is used.
  if [[ ! -t 0 ]]; then
    printf -v "$name" '%s' "$default"
    return 0
  fi

  if [[ -n "$default" ]]; then
    read -r -p "${label} [${default}]: " answer
    answer="${answer:-$default}"
  else
    read -r -p "${label}: " answer
  fi

  printf -v "$name" '%s' "$answer"
}

# Asks a yes or no question: INIT_* unset means ask, 1 means yes, 0 means no.
confirm() {
  local name="$1" label="$2" answer

  if [[ -n "${!name:-}" ]]; then
    [[ "${!name}" == "1" ]]
    return
  fi

  if [[ ! -t 0 ]]; then
    return 1
  fi

  read -r -p "${label} [Y/n]: " answer
  [[ -z "$answer" || "$answer" =~ ^[Yy] ]]
}

# Runs a command in the PHP image, as the current user, in the project.
in_docker() {
  docker run --rm -u "$(id -u):$(id -g)" \
    -v "${ROOT}:/app" -w /app -e HOME=/tmp \
    -e COMPOSER_HOME=/tmp/composer \
    "$PHP_IMAGE" "$@"
}

# Replaces each "*" of composer.json with ^ and the installed version.
# The text is PHP for php -r, so the shell must not expand it.
# shellcheck disable=SC2016
PIN_LATEST='
$lock = json_decode(file_get_contents("composer.lock"), true);
$installed = [];
foreach (array_merge($lock["packages"], $lock["packages-dev"]) as $package) {
  $installed[$package["name"]] = ltrim($package["version"], "v");
}
$composer = json_decode(file_get_contents("composer.json"), true);
foreach (["require", "require-dev"] as $section) {
  foreach ($composer[$section] ?? [] as $name => $range) {
    if ($range === "*" && isset($installed[$name])) {
      $composer[$section][$name] = "^" . $installed[$name];
    }
  }
}
file_put_contents(
  "composer.json",
  json_encode($composer, JSON_PRETTY_PRINT | JSON_UNESCAPED_SLASHES) . "\n"
);
'

# PHP name: my-feature gives MyFeature.
camel_case() {
  local word out=""

  IFS='-' read -r -a words <<<"$1"
  for word in "${words[@]}"; do
    out+="${word^}"
  done

  echo "$out"
}

# The files of the template that can hold a placeholder: not .git, not the
# dependencies, not this script nor its tests (they hold placeholders as text).
# find and grep -I exist in every grep, GNU or busybox.
template_files() {
  find . \( -name .git -o -name vendor \) -prune -o -type f \
    ! -name init.sh ! -name init.bats -print0
}

# Prints the lines of a file that match a pattern (nothing when none do), and
# stops the script when grep itself fails.
matches() {
  local status=0

  grep -In "$1" "$2" || status=$?
  [[ "$status" -le 1 ]] || die "grep failed on $2"
}

# VALUES
# ================
ask PACKAGE_SLUG "Package slug (lowercase, kebab-case)"
[[ "$PACKAGE_SLUG" =~ ^[a-z][a-z0-9]*(-[a-z0-9]+)*$ ]] ||
  die "the slug must be lowercase kebab-case, got '${PACKAGE_SLUG}'"

ask PACKAGE_NAME "PHP name (CamelCase)" "$(camel_case "$PACKAGE_SLUG")"
[[ "$PACKAGE_NAME" =~ ^[A-Z][A-Za-z0-9]*$ ]] ||
  die "the PHP name must be CamelCase, got '${PACKAGE_NAME}'"

ask PACKAGE_DESCRIPTION "One-line description"
[[ -n "$PACKAGE_DESCRIPTION" ]] || die "the description is required"
[[ "$PACKAGE_DESCRIPTION" != *[\"\\]* ]] ||
  die "the description must not contain a double quote or a backslash"

ask SERVICE_DESK_TOKEN "GitLab Service Desk address (optional, Enter to skip)"

export PACKAGE_SLUG PACKAGE_NAME PACKAGE_DESCRIPTION SERVICE_DESK_TOKEN

# REPLACEMENT
# ================
cd "$ROOT"

# The note for the people who start from the template is not for the package.
perl -0pi -e 's/<!-- template:start -->.*?<!-- template:end -->\n+//s' README.md

while IFS= read -r -d '' file; do
  [[ -n "$(matches '{{' "$file")" ]] || continue
  perl -pi -e '
    s/\{\{PACKAGE_SLUG\}\}/$ENV{PACKAGE_SLUG}/g;
    s/\{\{PACKAGE_NAME\}\}/$ENV{PACKAGE_NAME}/g;
    s/\{\{PACKAGE_DESCRIPTION\}\}/$ENV{PACKAGE_DESCRIPTION}/g;
  ' "$file"
done < <(template_files)

leftover=""
while IFS= read -r -d '' file; do
  found="$(matches '{{[A-Z_]*}}' "$file")"
  [[ -z "$found" ]] || leftover+="${file}:${found}"$'\n'
done < <(template_files)
[[ -z "$leftover" ]] || die "placeholders left:"$'\n'"${leftover}"

# The file of the service provider has the name of its class, and the config
# file that it merges must exist.
mv src/ServiceProvider.php "src/${PACKAGE_NAME}ServiceProvider.php"
mkdir -p config
cat >"config/${PACKAGE_SLUG}.php" <<'PHP'
<?php

declare(strict_types=1);

return [];
PHP

# INSTALL AND PUBLISH
# ================
# The files that laravel-dev-tools provides are never copied in the template:
# they come from the version that is installed, so they are up to date.
installed=0
question="Install and publish the dev-tools files (runs in Docker)?"
if confirm INIT_INSTALL "$question"; then
  command -v docker >/dev/null || die "docker is needed for the install"

  # The git hooks of dev-tools need a repository.
  [[ -d .git ]] || git init -q -b main

  # The template asks for the latest version of every tool, so that a new
  # package starts up to date whatever the major is. Once installed, each "*"
  # becomes the range of the version that was installed (^X.Y.Z).
  in_docker bash -c "
    set -e
    composer install --no-interaction --no-progress
    php -r '${PIN_LATEST}'
    composer update --lock --no-interaction --no-progress
    bash ${DEV_TOOLS_SETUP} --publish
    bash ${DEV_TOOLS_SETUP} --publish=gitlab-ci
    bash ${DEV_TOOLS_SETUP} --publish=governance
  "
  installed=1
fi

# The governance stub leaves TODO lines, which this package can fill.
export TODO_DESK="TODO: add your project service desk email"
export TODO_SCOPE="TODO: describe what this package interacts with"
export SCOPE_LINE="\`zairakai/${PACKAGE_SLUG}\`: ${PACKAGE_DESCRIPTION}"
if [[ -f SECURITY.md ]]; then
  if [[ -n "$SERVICE_DESK_TOKEN" ]]; then
    perl -pi -e 's/$ENV{TODO_DESK}/$ENV{SERVICE_DESK_TOKEN}/' SECURITY.md
  else
    perl -ni -e 'print unless /$ENV{TODO_DESK}/' SECURITY.md
  fi

  perl -pi -e 's/<!-- $ENV{TODO_SCOPE}.*-->/$ENV{SCOPE_LINE}/' SECURITY.md
fi

# CLEANUP
# ================
# The tests of the template are not the tests of the new package, which still
# needs its folders (phpunit and phpstan read them).
rm -rf -- "${ROOT}/scripts" "${ROOT}/tests"
mkdir -p "${ROOT}/tests/Unit" "${ROOT}/tests/Feature"
touch "${ROOT}/tests/Unit/.gitkeep" "${ROOT}/tests/Feature/.gitkeep"

echo "zairakai/${PACKAGE_SLUG} is ready."

# CHECK
# ================
if [[ "$installed" == "1" ]]; then
  # The published files are formatted as the quality tools want them.
  in_docker make quality-fix || echo "init: make quality-fix reported problems"

  if confirm INIT_QUALITY "Run make quality now?"; then
    in_docker make quality
  fi
else
  echo "Next, in the PHP image:"
  echo "  composer install"
  echo "  bash ${DEV_TOOLS_SETUP} --publish"
  echo "  bash ${DEV_TOOLS_SETUP} --publish=gitlab-ci"
  echo "  bash ${DEV_TOOLS_SETUP} --publish=governance"
  echo "  make quality-fix"
  echo "  make quality"
fi
