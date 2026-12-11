# Changelog

All notable changes to the Mistral Vibe runtime plugin are recorded here.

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
