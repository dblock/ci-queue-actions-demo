# ci-queue-actions-demo

[![Test](https://github.com/dblock/ci-queue-actions-demo/actions/workflows/test.yml/badge.svg)](https://github.com/dblock/ci-queue-actions-demo/actions/workflows/test.yml)

A demo of [ci-queue](https://github.com/Shopify/ci-queue) distributing tests across GitHub Actions jobs without a Redis server outside the workflow.

For a generic solution that works with any test runner, see [bored-ci](https://github.com/dblock/bored-ci). This demo applies the same idea, described in [Work Stealing on GitHub Actions Without a Database](https://code.dblock.org/2026/12/04/work-stealing-on-github-actions-without-a-database.html), to ci-queue, using [an experimental `actions://` queue](https://github.com/dblock/ci-queue/compare/main...dblock/actions-queue) that is not part of ci-queue.

## How It Works

<img src="assets/how-it-works.svg" alt="A queue job runs Valkey and opens a Pinggy TCP tunnel, uploads a workflow artifact named after the tunnel's address, and the workers list the artifacts, connect through the tunnel with an OIDC token, and reserve tests." width="760">

Jobs in a workflow run cannot reach each other, so ci-queue normally needs a Redis server that all of them can reach. Here one job of the [Test](.github/workflows/test.yml) workflow hosts the queue instead.

1. The queue job runs [Valkey](https://valkey.io) as a service container, and `ci-queue-actions host` opens a [Pinggy](https://pinggy.io) TCP tunnel to it, behind a gate that only admits jobs of the same workflow run.
2. It uploads a workflow artifact whose name carries the tunnel's host and port.
3. Each worker runs `minitest-queue --queue actions://`, which lists the run's artifacts until that one appears.
4. The workers connect through the tunnel, prove that they belong to the run with a GitHub OIDC token, and reserve tests until the queue is empty. The queue job runs `minitest-queue report`, which waits for them and fails when a test failed.

## Results

The test suite is fake: 60 tests in 12 files that sleep for 160 seconds in total, so that only its timing matters.

<img src="assets/results.svg" alt="Workflow wall time for the demo's 60 tests, one run each: 181s in one job, 90s with parallel_tests-ci on 3 shards, and 100s with ci-queue on 3 workers." width="640">

| Workflow | Jobs | Wall Time |
| --- | --- | --- |
| [Baseline](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47534043735), `rake test` in one job | 1 | 3m01s |
| [parallel_tests-ci](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47536300141), 3 shards and a planning job | 4 | 1m30s |
| [ci-queue](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47536227541), 3 workers and a queue job | 4 | 1m40s |

The [parallel_tests-ci](https://github.com/dblock/parallel_tests-ci) run is from the [dblock/parallel-tests-ci](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/parallel-tests-ci) branch, which splits the test files into 3 fixed shards before the tests start. It is a cold run that groups files by size, because parallel_tests-ci only records timing history on the default branch.

## Usage

Run the tests in one process.

```bash
bundle install
bundle exec rake test
```

Run them from a local queue, with as many workers as needed.

```bash
docker run --rm -d -p 6379:6379 valkey/valkey
bundle exec minitest-queue --queue redis://localhost:6379 --build 1 --worker 1 --timeout 60 run -Itest test/*_test.rb
```

## License

[MIT](LICENSE)
