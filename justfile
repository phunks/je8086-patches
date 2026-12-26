set shell := ["bash", "-eu", "-o", "pipefail", "-c"]
set positional-arguments

default:
    @just --list

# Fetch the pinned Gearmulator revision and all its pinned submodules.
fetch:
    @bash scripts/prepare.sh fetch

# Apply the Gearmulator patch; safe to run again.
patch: fetch
    @bash scripts/prepare.sh patch

# Build the native macOS AU. Does not install anything.
build config="Release": patch
    @bash scripts/build.sh build "$1"

# Build and run the MIDI Learn and host-loop regression tests.
test config="Debug": patch
    @bash scripts/build.sh test "$1"
