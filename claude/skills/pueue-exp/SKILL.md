---
name: pueue-exp
description: >-
  Launches, monitors and reports long GPU training runs through the pueue task queue: one pueue group per
  GPU, one approved and fully expanded `pueue add` per run, smoke-then-full chains with `--after`,
  completion via `pueue wait`, and no conclusion before the project's convergence check. Reads per-project
  values from .claude/pueue-exp.toml. Use when starting, chaining, stopping or watching a training run or
  long experiment, or when reporting or comparing its results.
when_to_use: >-
  学習を回す・pueue に積む・学習を止める・学習の結果を報告する・収束したか確かめる、と言われたとき。
allowed-tools:
  - Bash(pueue status *)
  - Bash(pueue log *)
  - Bash(pueue wait *)
  - Bash(pueue group)
  - Bash(nvidia-smi)
  - Bash(nvidia-smi --query-gpu=*)
---

# pueue-exp

1. **Change the queue only with approval.** `pueue add`, `kill`, `remove`, `group add`, and starting the daemon
   run only after the user approves the exact, fully expanded command.
2. **One literal command per run, on configured GPUs only.** Never build commands with shell loops or variables
   (an empty variable silently changes the GPU or arguments); never guess a GPU number.
3. **No conclusion before convergence.** "Works", "doesn't work" or "stop" needs the convergence check;
   otherwise report "not converged, conclusion deferred".

Checked against pueue 4.0.5 (`pueue add --help`, `wait --help`, `group --help`). On another version, re-check
the flags used here.

## Project config

Per-project values live in `<project>/.claude/pueue-exp.toml`; read it directly. Fields and placeholders are
documented in [pueue-exp.example.toml](pueue-exp.example.toml).

- **Missing:** watching and reporting still work (`pueue status`, `pueue log`). Before a launch, ask for the
  values (workdir, which GPUs are the user's, command, log path, curve and metric, convergence check) and offer
  to write the file from the example.
- No `convergence_check` key: report the metric's last values as facts and "convergence not checked,
  conclusion deferred".

## Launch

```
Launch progress:
- [ ] 1. pueue installed: `command -v pueue`
- [ ] 2. Daemon up: `pueue status`
- [ ] 3. Config read; run name, GPU and args agreed
- [ ] 4. GPU free and listed in config
- [ ] 5. Group exists: `pueue group`
- [ ] 6. Exact commands shown and approved
- [ ] 7. Added; stored command checked
- [ ] 8. Completion watch started
```

1. No pueue: stop and tell the user (install from https://github.com/Nukesor/pueue).
2. Daemon down: ask before starting it (`pueued -d`, or the user's service manager).
4. `nvidia-smi --query-gpu=index,memory.used,utilization.gpu --format=csv`. Busy: queue behind the running task
   (the group runs one at a time) or ask for another listed GPU.
5. Missing group: `pueue group add gpuN --parallel 1` goes into the approval in step 6.
6. Fill the config into this shape and show every command verbatim:
   ```
   pueue add -g <group> -l <name> -w <workdir> -p -- '<log dir mkdir> && <env> <command> > <log> 2>&1'
   ```
   Example with the example config, run `lr3e-4`, GPU 1:
   ```
   pueue add -g gpu1 -l lr3e-4 -w /home/you/src/example-project -p -- 'mkdir -p runs/lr3e-4 && CUDA_VISIBLE_DEVICES=1 PYTHONUNBUFFERED=1 uv run python train.py --run-name lr3e-4 --lr 3e-4 > runs/lr3e-4/train.log 2>&1'
   ```
   The single-quoted string reaches pueue's shell intact. Env goes in the string because pueue otherwise runs
   the task with the environment it captured from the calling shell. `-p` prints only the task id.
   - **Smoke then full run:** add the smoke run, then the full run with `--after <smoke id>` placed before
     `--`. It starts only if the smoke run succeeds and fails if it fails, so the full run is never forgotten.
   - **Several runs:** one `pueue add` each; runs on the same GPU queue in its group.
7. `pueue status columns=id,status,label,command,path label=<name>`: GPU, args, log path and workdir must match
   what was approved. Mismatch: tell the user and propose `pueue kill <id>` / `pueue remove <id>`.
8. Run `pueue wait <id> -q` with Bash `run_in_background`; you are re-invoked when the task ends.

## Watch

- Early health check: when the first log output is due (first steps or first evaluation), check the task is
  `Running` and the log is growing (`ls -l <log>`, `tail -n 5 <log>`). A hung task never ends, so silence is
  not progress.
- When `pueue wait` returns, read the result from `pueue status columns=id,status,label label=<name>` and the
  tail of the log (`pueue log <id> --lines 30` when output is not redirected).
- Stop: `pueue kill <id>` with explicit ids only (without ids it kills the whole default group). Before asking,
  state the reason and what is lost (for example checkpoints saved only at the end).

## Report

```
Report progress:
- [ ] Status, task id, log path, last metric values
- [ ] Convergence check run and its verdict quoted
- [ ] Comparisons made at the same step and schedule
```

- Run `convergence_check` with the run's placeholders filled and quote its verdict line. "Still improving":
  write "not converged, conclusion deferred" and propose extending the run. Inconclusive or no check: same
  wording.
- Compare runs only at the same step under the same learning-rate schedule. Schedules that depend on the total
  step count (one-cycle, cosine) put step k of a short run at a different phase than step k of a long one.
