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

The test suite is fake: 60 tests in 12 files that sleep for 180 seconds in total, so that only its timing matters. It is skewed on purpose: one file holds half of the run time in five 18-second tests, another holds 40 seconds, and the tests of the other ten files take a second each.

<img src="assets/results.svg" alt="Workflow wall time for the demo's 60 tests, one run each: 198s in one job, 173s with parallel_tests-ci on 3 shards, 94s with bored-ci on 3 workers, and 100s with ci-queue on 3 workers." width="640">

| Workflow | Branch | Jobs | Wall Time |
| --- | --- | --- | --- |
| [One job](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47541417653), `rake test` | [dblock/serial](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/serial) | 1 | 3m18s |
| [parallel_tests-ci](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47541416831), 3 shards and a planning job | [dblock/parallel-tests-ci](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/parallel-tests-ci) | 4 | 2m53s |
| [bored-ci](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47543522447), 3 workers and a coordinator job | [dblock/bored-ci](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/bored-ci) | 4 | 1m34s |
| [ci-queue](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47541400827), 3 workers and a queue job | [main](https://github.com/dblock/ci-queue-actions-demo/tree/main) | 4 | 1m40s |

[parallel_tests-ci](https://github.com/dblock/parallel_tests-ci) assigns whole files to shards before the tests start. Its run here is a cold one that groups files by size, because it only records timing history on the default branch, and it put both slow files in the same shard, which ran 141 seconds of tests. Timing history would separate them, but the slow file cannot be split, so no assignment of files gets a shard under 90 seconds of tests. [bored-ci](https://github.com/dblock/bored-ci) hands out tasks as workers ask for them, and a task can be anything: its branch lists single tests as `file:name` with `bin/list-tests` and runs each batch of them with `bin/run-tests`, so the long tests spread over the 3 workers. When its tasks were test files, the slow file ran alone on one worker and the run took 1m51s. ci-queue hands out single tests too, from inside the test framework, with nothing to list or to write.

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
