# Changelog

All notable changes to the Mistral Vibe runtime plugin are recorded here.

## Unreleased

- State the platform support as Linux x86_64 and macOS arm64
  (`aarch64-apple-darwin`), matching the signed index entries for 0.1.0 and
  0.2.0, which list both platforms. Verified for the 0.2.0 release (the
  3.2.1 lock) on macOS arm64 (zajcaair, core v0.46.1 kit, 2026-12-12) with
  model-free checks only: the hashed `requirements-3.2.1.txt` lock installs
  on macOS arm64 (`vibe --version` prints `vibe 3.2.1`), and kit lint,
  double build + verify, detect-check, path-check, `prove` against the
  attested darwin daemon archive and the scripted smoke (lock-range,
  version-probe, welcome blocked, `session_input_blocked` refusal, V5 core
  done) pass. Index admission alone does not prove the runtime program
  works on a platform (`prove` never launches `vibe`); the smoke runs are
  the evidence. The rig V5 E2E is Linux-only by construction (it reads
  `/proc`); PTY captures and the descriptor timings stay Linux
  measurements.
- Run the `aarch64-apple-darwin` row in the plugin CI (`platforms` input
  in `.github/workflows/ci.yml`), so the macOS arm64 claim above is
  re-proven by CI on every pull request and release instead of resting on
  the manual run. README names CI as the evidence.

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
