# country_generator

A generator for generating country in dart with [countries](https://github.com/countries/countries).

## Getting Started
### Install
Add the following lines in your pubspec.yaml file

```yaml
dev_dependencies:
  build_runner: ^latest_version
  country_generator: ^latest_version
```

[![pub package](https://img.shields.io/pub/v/country_generator.svg)](https://pub.dartlang.org/packages/country_generator)

### Configure
Add configuration at the bottom or add nothing to use default path
- default:
```yaml
country_generator:
  generate: country
  sourceFolder: countries
  outputFolder: lib/gen
```
- customize
```yaml
country_generator:
  generate: country
  sourceFolder: your/submodule/path
  outputFolder: your/output/path
```

- `generate`: which generator to run, `country` (default) or `country_subdivision`
- `sourceFolder`: folder holding the `countries` data
- `outputFolder`: folder receiving the generated files

### Run
```shell
flutter packages pub run build_runner build
```

## Maintainer

[Jack Liu](https://github.com/aaassseee)