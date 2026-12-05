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

The test suite is fake: 60 tests in 12 files that only sleep, for 180 seconds in total. It is lopsided on purpose. One file holds half of the run time in five 18-second tests, another holds 40 seconds, and every test in the other ten files takes a second.

<img src="assets/results.svg" alt="Workflow wall time for the demo's 60 tests, one run each: 198s in one job, 173s with parallel_tests-ci on 3 shards, 141s with specbandit on 3 workers, 100s with ci-queue on 3 workers, 98s with ci-queue and an external Redis server, 94s with specbandit queueing single examples, and 84s with bored-ci on 3 workers." width="640">

| Workflow | Branch | Jobs | Wall Time |
| --- | --- | --- | --- |
| [One job](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47541417653), `rake test` | [dblock/serial](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/serial) | 1 | 3m18s |
| [parallel_tests-ci](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47541416831), 3 shards and a planning job | [dblock/parallel-tests-ci](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/parallel-tests-ci) | 4 | 2m53s |
| [specbandit](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47558625123), 3 workers and a queue job | [dblock/specbandit](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/specbandit) | 4 | 2m21s |
| [ci-queue](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47541400827), 3 workers and a queue job | [main](https://github.com/dblock/ci-queue-actions-demo/tree/main) | 4 | 1m40s |
| [ci-queue with an external Redis server](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47556998346), 3 workers and a queue job | [dblock/ci-queue-redis](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/ci-queue-redis) | 4 | 1m38s |
| [specbandit with `push --examples`](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47560078549), 3 workers and a queue job | [dblock/specbandit-examples](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/specbandit-examples) | 4 | 1m34s |
| [bored-ci](https://github.com/dblock/ci-queue-actions-demo/actions/runs/47555074193), 3 workers and a coordinator job | [dblock/bored-ci](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/bored-ci) | 4 | 1m24s |

Each workflow ran once, so differences of a few seconds mean nothing. The difference that matters is between deciding who runs what before the tests start and deciding while they run.

### Handing Out Files

[specbandit](https://github.com/factorialco/specbandit) keeps a queue in Redis too, but of files rather than tests. One worker took the 90-second file as its fourth and ran 105 seconds of tests, while the other two finished after 20 and 55 seconds. Its workers waited 12 to 17 seconds for Redis, so with a Redis server that is already there the tests would finish in about 1m58s.

specbandit 1.4.0 cannot queue anything smaller than a file. [factorialco/specbandit#31](https://github.com/factorialco/specbandit/pull/31) adds `push --examples`, which queues single RSpec examples, and the [dblock/specbandit-examples](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/specbandit-examples) branch runs an RSpec copy of the same 60 tests with it. The three workers ran 19, 19 and 22 examples and finished within two seconds of each other, in 1m34s. They waited 11 to 12 seconds for Redis, so with a Redis server that is already there the tests would finish in about 1m22s.

### Without the Wait for Redis

ci-queue normally uses a Redis server that runs all the time. The [dblock/ci-queue-redis](https://github.com/dblock/ci-queue-actions-demo/tree/dblock/ci-queue-redis) branch measures what that would save: its workers connect to Redis as a plain `redis://` server and print how long they waited for it. Each waited 11 seconds, and the last one finished 92 seconds after the run started, so with a Redis server that is already there the tests would finish in about 1m21s.

### Splitting Up Front

[parallel_tests-ci](https://github.com/dblock/parallel_tests-ci) gives each shard a fixed list of test files before any test runs. Here it put both slow files in the same shard, which ran 141 seconds of tests while the other two shards finished early and sat idle.

A better split would not help much. The slow file alone is 90 seconds, and a file cannot be divided between shards, so no split finishes faster than that.

### Handing Out Work as It Runs

[bored-ci](https://github.com/dblock/bored-ci) and ci-queue keep a queue instead. A worker takes a few tests, runs them, and comes back for more, so no worker is idle while there is work left.

Both hand out single tests rather than files, which is what lets the five 18-second tests of the slow file run on three workers at once. With bored-ci that takes two lines in the [workflow](https://github.com/dblock/ci-queue-actions-demo/blob/dblock/bored-ci/.github/workflows/test.yml): `list: tests` in the coordinator and `serve: minitest` in the workers. With ci-queue it comes with the test framework.

When bored-ci handed out files instead of tests, the slow file kept one worker busy to the end, and the run took 1m51s.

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
