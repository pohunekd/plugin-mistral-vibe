# Changelog

All notable changes to the Mistral Vibe runtime plugin are recorded here.

## Unreleased

- Accept exactly one lower (`>=X.Y`) and one upper (`<Z.W`) bound from the
  lock's `python_requires` in `scripts/install-upstream.sh` and refuse
  anything else (an extra bound, a `!=` clause, another operator, a
  missing bound, a three-component version) with the range named. The old
  parser took the last upper bound (so `>=3.12,<3.15,<3.16` installed with
  `<3.16`) and ignored other clauses.
- State the platform support as Linux x86_64 and macOS arm64
  (`aarch64-apple-darwin`), matching the signed index entries for 0.1.0 and
  0.2.0, which list both platforms. Verified for the 0.2.0 release (the
  3.2.1 lock) on macOS arm64 with model-free checks only: a manual run on
  a macOS arm64 machine (core v0.46.1 kit, 2026-12-12; summary in board
  artifact `a-abf0400938c8`) installed the hashed `requirements-3.2.1.txt`
  lock (`vibe --version` printed `vibe 3.2.1`) and passed kit lint, double
  build + verify, detect-check, path-check, `prove` against the attested
  darwin daemon archive and the scripted smoke (lock-range, version-probe,
  welcome blocked, `session_input_blocked` refusal, V5 core done); the
  durable evidence is the darwin CI legs of run 49007247524, which ran the
  same lint/verify/detect-check/smoke (no `prove` step) green on
  `macos-15`. Index admission alone does not prove the runtime program
  works on a platform (`prove` never launches `vibe`); the smoke runs are
  the evidence. The rig V5 E2E is Linux-only by construction (it reads
  `/proc`); PTY captures and the descriptor timings stay Linux
  measurements.
- Run the `aarch64-apple-darwin` row in the plugin CI (`platforms` input
  in `.github/workflows/ci.yml`), so the macOS arm64 claim above is
  re-proven by CI on pull requests, on `main` and nightly instead of
  resting on the manual run (tag pushes get no darwin run; `release.yml`
  is unchanged). The plugin CI runs lint, double build + verify,
  detect-check and the live smoke on both platforms, and its `release`
  row downloads the attested daemon archive of the core tag and verifies
  its attestation; it has no `prove` step. README names CI as the
  evidence. The first CI run of the row failed at the upstream install
  (`mistralai-vibe-harness` 0.1.33
  requires Python <3.15; the `macos-15` image's bare `python3` is 3.15),
  so `scripts/install-upstream.sh` now reads the lock's Python range
  (`upstream.python_requires` in `compat/compatibility-lock.json`,
  >=3.12,<3.15) and picks an in-range interpreter ($PYTHON_BIN,
  python3.14/3.13/3.12, then python3), failing with a message naming the
  range when none is present; the `macos-15` image preinstalls 3.12-3.14,
  so no workflow setup is needed. README documents the range for macOS
  users, who hit the same failure with a default 3.15.

## 0.2.0

- Widen the supported range to the next major: `[3.1.2, 4.0.0)`
  (`below = "4.0.0"`), so every Mistral Vibe 3.x release at or above 3.1.2
  is accepted and 4.0.0 is refused (owner decision: every plugin's range runs
  to the next major, not the next minor).
- Support Mistral Vibe 3.2.1: pin the lock in `compat/RELEASE` to 3.2.1 with a
  fresh hashed requirements lock, and launch with `VIBE_ENABLE_AUTO_UPDATE=false`
  alongside the update-check opt-out. 3.2.1 draws the onboarding welcome as an
  inline box above the live composer; `onb_welcome` gained an anchored inline
  alternative. The rig and the V5 E2E scripts learned the 3.2.1 port pair and
  the `[models.stub]` config shape.

## 0.1.0

- Initial release: detection-only support for Mistral Vibe 3.1.2-3.1.3 on Linux x86_64 (screen + program-status detection, no resume).
