#!/usr/bin/env bash
# Upstream install of the Mistral Vibe runtime plugin.
#
# Installs the release pinned in `compat/RELEASE` into `$UPSTREAM_BIN` by
# creating an isolated virtualenv (`$UPSTREAM_BIN/.vibe-venv`) and installing
# the fully hashed requirements from `compat/requirements-<release>.txt`
# with `--only-binary :all: --no-deps` (no network beyond the hashed PyPI
# downloads, no build from source). A `vibe` symlink next to the venv points
# at the installed entry point, so the isolated daemon resolves the
# descriptor's `[runtime] program` to this locked install.
#
# The CI smoke step runs this script with the repository root as the working
# directory and `UPSTREAM_BIN` set to an absolute directory; the local smoke
# check does the same (see "Local checks" in README.md). Requirements: a
# CPython inside the lock's range (`upstream.python_requires` in
# `compat/compatibility-lock.json`, currently >=3.12,<3.15; the lock targets
# CPython 3.12 on x86_64-manylinux and also carries the macosx_11_0_arm64 and
# macosx_11_0_x86_64 wheels, so it installs on macOS arm64 too) and network
# access to PyPI for the hashed downloads. The interpreter is picked in this
# order: $PYTHON_BIN, python3.14, python3.13, python3.12, python3 — the first
# one inside the range wins, so a default python3.15 (macos-15 runners, some
# macOS installs) does not poison the install when an in-range interpreter is
# also present; with none in range the script fails naming the range.
set -euo pipefail

if [ -z "${UPSTREAM_BIN:-}" ]; then
  echo "install-upstream.sh: UPSTREAM_BIN is unset" >&2
  exit 1
fi
mkdir -p "$UPSTREAM_BIN"

version="$(sed -e 's/#.*//' compat/RELEASE | grep -v '^[[:space:]]*$' | tail -n 1 || true)"
if [ -z "$version" ]; then
  echo "install-upstream.sh: no release in compat/RELEASE" >&2
  exit 1
fi
if ! [[ "$version" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
  echo "install-upstream.sh: invalid release '$version' in compat/RELEASE (want MAJOR.MINOR.PATCH)" >&2
  exit 1
fi

requirements="compat/requirements-${version}.txt"
if [ ! -f "$requirements" ]; then
  echo "install-upstream.sh: missing lock file '$requirements'" >&2
  exit 1
fi

# Pick a CPython inside the lock's declared range. The range is read from
# the compat lock (`upstream.python_requires`), never restated here, so a
# future lock widening or narrowing moves install and docs together. The
# lock is read with the first interpreter found among the candidates below
# (any CPython can parse the JSON, in range or not); with none found the
# script fails before touching the range.
lock="compat/compatibility-lock.json"
lock_reader=""
for candidate in "${PYTHON_BIN:-}" python3.14 python3.13 python3.12 python3; do
  [ -n "$candidate" ] || continue
  resolved="$(command -v "$candidate" 2>/dev/null || true)"
  [ -n "$resolved" ] || continue
  lock_reader="$resolved"
  break
done
if [ -z "$lock_reader" ]; then
  echo "install-upstream.sh: no python3 interpreter found to read $lock (tried: ${PYTHON_BIN:-<unset>} python3.14 python3.13 python3.12 python3)" >&2
  exit 1
fi
python_range="$("$lock_reader" -c 'import json,sys; print(json.load(open(sys.argv[1]))["upstream"]["python_requires"])' "$lock")"
case "$python_range" in
  '>='*',<'*)
    python_min="${python_range%%,*}"; python_min="${python_min#[>]=}"
    python_below="${python_range##*<}"
    if ! [[ "$python_min" =~ ^[0-9]+\.[0-9]+$ && "$python_below" =~ ^[0-9]+\.[0-9]+$ ]]; then
      echo "install-upstream.sh: cannot parse python range '$python_range' in $lock (want '>=X.Y,<Z.W' with integer major/minor)" >&2
      exit 1
    fi
    ;;
  *)
    echo "install-upstream.sh: cannot parse python range '$python_range' in $lock (want '>=X.Y,<Z.W')" >&2
    exit 1
    ;;
esac
python_min_major="${python_min%%.*}"; python_min_minor="${python_min#*.}"
python_below_major="${python_below%%.*}"; python_below_minor="${python_below#*.}"
for part in "$python_min_major" "$python_min_minor" "$python_below_major" "$python_below_minor"; do
  if ! [[ "$part" =~ ^[0-9]+$ ]]; then
    echo "install-upstream.sh: cannot parse python range '$python_range' in $lock (want '>=X.Y,<Z.W' with integer major/minor)" >&2
    exit 1
  fi
done

in_range() {
  "$1" -c 'import sys
lo = (int(sys.argv[1]), int(sys.argv[2]))
hi = (int(sys.argv[3]), int(sys.argv[4]))
raise SystemExit(0 if lo <= sys.version_info[:2] < hi else 1)' \
    "$python_min_major" "$python_min_minor" "$python_below_major" "$python_below_minor" 2>/dev/null
}

seen=""
python_bin=""
for candidate in "${PYTHON_BIN:-}" python3.14 python3.13 python3.12 python3; do
  [ -n "$candidate" ] || continue
  resolved="$(command -v "$candidate" 2>/dev/null || true)"
  if [ -z "$resolved" ]; then
    continue
  fi
  case " $seen " in *" $resolved "*) continue ;; esac
  seen="$seen $resolved"
  if in_range "$resolved"; then
    python_bin="$resolved"
    break
  fi
done

if [ -z "$python_bin" ]; then
  echo "install-upstream.sh: no CPython in the lock's supported range $python_range found (tried: ${PYTHON_BIN:-<unset>} python3.14 python3.13 python3.12 python3; seen: ${seen:-none})" >&2
  echo "install-upstream.sh: install a $python_range interpreter or set PYTHON_BIN to one" >&2
  exit 1
fi

"$python_bin" -m venv "$UPSTREAM_BIN/.vibe-venv"
"$UPSTREAM_BIN/.vibe-venv/bin/pip" install --require-hashes --only-binary :all: --no-deps \
  -r "$requirements"
ln -sf ".vibe-venv/bin/vibe" "$UPSTREAM_BIN/vibe"

if [ "$("$UPSTREAM_BIN/vibe" --version)" != "vibe $version" ]; then
  echo "install-upstream.sh: installed vibe does not report 'vibe $version'" >&2
  exit 1
fi
