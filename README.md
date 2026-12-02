# Micro Agent Benchmark

A deliberately tiny pass/fail benchmark for micro agents (femtoclaw, mimiclaw,
zclaw and similar). Step one is just: *does the agent work at all?*
Ask it `What is 5 + 5?`, check the answer, report PASS or FAIL.

Plain POSIX `sh`. No dependencies. Any agent that takes a prompt and prints a
final answer can be tested.

## Run

```sh
./run.sh agents/oracle.sh        # harness self-test: must be 14/14 PASS
./run.sh agents/wrong.sh         # harness self-test: must be 0/14 PASS
./run.sh -v agents/cx-agent.sh   # a real agent (see docs/setup.md)
./run.sh -n add agents/cx-agent.sh   # only tasks whose id contains "add"
```

Exit status is 0 only if every task passes, so it works in CI.

## Tasks

Tab-separated files in `tasks/`: `id  match  expected  prompt`.

| File | Level | Examples |
|---|---|---|
| `level1-arithmetic.tsv` | 1 | `What is 5 + 5?`, `2 + 3 * 4` |
| `level2-simple-facts.tsv` | 2 | capital of France, exact reply `pong` |

Match types: `token` (expected value appears as a standalone word or number,
case-insensitive, so `100` does not satisfy `10`) and `exact` (whole answer
equals expected).

## Adding an agent

An agent is an executable: prompt in `$1`, final answer on stdout, exit 0 on
success. See `agents/cx-agent.sh` for the CX micro agents.

## Roadmap

1. Level 1-2: does the agent answer at all (this repo today).
2. Fix whatever fails.
3. Tool use: read/write files, `get_current_time`.
4. Virtual Matter MCP tasks.
