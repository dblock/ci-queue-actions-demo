# ci-queue-actions-demo

[![Test](https://github.com/dblock/ci-queue-actions-demo/actions/workflows/test.yml/badge.svg)](https://github.com/dblock/ci-queue-actions-demo/actions/workflows/test.yml)

A demo of [ci-queue](https://github.com/Shopify/ci-queue) distributing tests across GitHub Actions jobs without a Redis server outside the workflow.

The test suite is fake: 60 tests in 12 files that sleep for 160 seconds in total, so that only its timing matters.

## Usage

```bash
bundle install
bundle exec rake test
```

## Baseline

On `main`, the [Test](.github/workflows/test.yml) workflow runs the whole suite in one job.

## License

[MIT](LICENSE)
