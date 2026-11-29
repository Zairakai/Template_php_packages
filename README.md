<!-- template:start -->
<p align="center">
  <img src="assets/banner.png" width="720" alt="Zairakai php-package template: start a new zairakai Composer package" />
</p>

# Zairakai php-package Template

[![Main][tpl-pipeline-main-badge]][tpl-pipeline-main-link]
[![Develop][tpl-pipeline-develop-badge]][tpl-pipeline-develop-link]

Template of a new `zairakai/*` Composer package for Laravel: PHP 8.4, Laravel 12 and 13, Orchestra Testbench, and the quality tooling of `zairakai/laravel-dev-tools`.

It holds only what the package itself needs. The rest comes from dev-tools when you install, so a new package starts up to date.

<details>
<summary>Start a new package from this template</summary>

1. Copy this folder, then run `bash scripts/init.sh`. It asks for the slug, the PHP name, the description and the optional Service Desk address, replaces the placeholders, installs in Docker, publishes the files of dev-tools, formats them with `make quality-fix` and removes itself.
2. Reduce `.gitignore` to what the new repository really needs: it lists a lot on purpose, so delete the groups that do not apply. Keep the personal blocks of the [handbook standard][gitignore-standard].
3. Replace the banner and the icon in `assets/`, then fill in the Features and Usage sections of the README.

</details>

<details>
<summary>What dev-tools publishes and what stays in the template</summary>

| Published by `zairakai/laravel-dev-tools` | Kept in the template |
| :--- | :--- |
| `LICENSE`, `.gitattributes`, `.editorconfig`, `Makefile` | `composer.json`, `.gitignore`, `README.md` |
| The configs: `phpstan.neon`, `phpunit.xml`, `pint.json`, `phpinsights.php`, `rector.php`, `baseline.neon` | `src/ServiceProvider.php`, `assets/` |
| The Composer scripts, added to `composer.json` | `scripts/init.sh` and its tests, removed after the first run |
| `.gitlab-ci.yml` and the git hooks | |
| `SECURITY.md`, `CONTRIBUTING.md`, `CODE_OF_CONDUCT.md` | |

The versions of the tools in `composer.json` are `*`: after the install, `init.sh` writes the range of the version that was installed.

</details>

The README of the new package starts below the line: `init.sh` removes everything above it.

[tpl-pipeline-main-badge]: https://gitlab.com/zairakai/templates/php-packages/badges/main/pipeline.svg?ignore_skipped=true&key_text=Main
[tpl-pipeline-main-link]: https://gitlab.com/zairakai/templates/php-packages/-/commits/main
[tpl-pipeline-develop-badge]: https://gitlab.com/zairakai/templates/php-packages/badges/develop/pipeline.svg?ignore_skipped=true&key_text=Develop
[tpl-pipeline-develop-link]: https://gitlab.com/zairakai/templates/php-packages/-/commits/develop
[gitignore-standard]: https://gitlab.com/zairakai/handbook/-/blob/main/standards/gitignore.md

---
<!-- template:end -->

<p align="center">
  <img src="assets/banner.png" width="720" alt="zairakai/{{PACKAGE_SLUG}}: {{PACKAGE_DESCRIPTION}}" />
</p>

# zairakai/{{PACKAGE_SLUG}}

[![Main][pipeline-main-badge]][pipeline-main-link]
[![Develop][pipeline-develop-badge]][pipeline-develop-link]
[![Coverage][coverage-badge]][coverage-link]

[![License][license-badge]][license]
[![Security][security-badge]][security]
[![Packagist][packagist-badge]][packagist]
[![Release][gitlab-release-badge]][gitlab-release]

[![PHP][php-badge]][php]
[![Laravel][laravel-badge]][laravel]
[![Static Analysis][phpstan-badge]][phpstan]
[![Code Style][pint-badge]][pint]

{{PACKAGE_DESCRIPTION}}

---

## Features

- TODO

---

## Requirements

PHP 8.4 or higher, Laravel 12 or 13.

---

## Install

```bash
composer require zairakai/{{PACKAGE_SLUG}}
```

---

## Usage

TODO

---

## Development

```bash
make quality       # pint + phpstan + insights + markdownlint
make quality-fix   # auto-fix all fixable issues
make test          # phpunit
```

---

## Getting Help

[![License][license-badge]][license]
[![Security Policy][security-badge]][security]
[![Issues][issues-badge]][issues]

Made by [Zairakai][ecosystem]

## Statistics

![Statistics of {{PACKAGE_SLUG}}][stats-card]

<!-- Reference Links -->

[pipeline-main-badge]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/badges/main/pipeline.svg?ignore_skipped=true&key_text=Main
[pipeline-main-link]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/-/commits/main
[pipeline-develop-badge]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/badges/develop/pipeline.svg?ignore_skipped=true&key_text=Develop
[pipeline-develop-link]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/-/commits/develop
[coverage-badge]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/badges/main/coverage.svg
[coverage-link]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/-/commits/main

[license-badge]: https://img.shields.io/badge/license-MIT-blue.svg
[license]: ./LICENSE
[security-badge]: https://img.shields.io/badge/security-scanned-green.svg
[security]: ./SECURITY.md
[packagist-badge]: https://img.shields.io/packagist/v/zairakai/{{PACKAGE_SLUG}}
[packagist]: https://packagist.org/packages/zairakai/{{PACKAGE_SLUG}}
[gitlab-release-badge]: https://img.shields.io/gitlab/v/release/zairakai/php-packages/{{PACKAGE_SLUG}}?logo=gitlab
[gitlab-release]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/-/releases

[php-badge]: https://img.shields.io/badge/php-8.4-blue?logo=php
[php]: https://www.php.net
[laravel-badge]: https://img.shields.io/badge/Laravel-12%20%7C%2013-red?logo=laravel
[laravel]: https://laravel.com
[phpstan-badge]: https://img.shields.io/badge/static%20analysis-phpstan-5B2C6F.svg?logo=php
[phpstan]: https://phpstan.org
[pint-badge]: https://img.shields.io/badge/code%20style-pint-22C55E.svg
[pint]: https://laravel.com/docs/pint

[issues-badge]: https://img.shields.io/gitlab/issues/open-raw/zairakai%2Fphp-packages%2F{{PACKAGE_SLUG}}?logo=gitlab&label=Issues
[issues]: https://gitlab.com/zairakai/php-packages/{{PACKAGE_SLUG}}/-/issues
[ecosystem]: https://gitlab.com/zairakai
[stats-card]: https://gitlab.com/zairakai/gitlab-profile/-/raw/main/assets/projects/{{PACKAGE_SLUG}}.svg
