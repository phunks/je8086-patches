# JE8086 local build patches

An unofficial, source-only patch set for [Gearmulator](https://github.com/dsp56300/gearmulator). It includes:

- JP-8000 v1.05: separate Upper and Lower stereo outputs after the part effects. `Out AB` still carries the complete mix. When using the individual returns, mute `Out AB` in the host and set the patch's Output Assign to `MIX OUT` for stereo effects.
- Independent Upper and Lower MIDI Learn assignments on the same panel controls.
- Continuous MIDI clock across DAW loop wraps, so tempo-synced delay tails can ring out. Playback start, stop, and seeks still behave as before. The firmware arpeggiator is no longer forced to restart at every wrap.

## Build on macOS

Install Git, [just](https://github.com/casey/just), CMake (3.26 or later) and Xcode Command Line Tools (`xcode-select --install`). From this directory:

```sh
just build            # native Release AU (arm64 or x86_64)
just build Debug      # optional Debug AU
just test             # MIDI Learn / transport regression tests
```

The build fetches Gearmulator and its submodules into `.work/gearmulator`, applies the patch, and produces `.work/gearmulator/bin/plugins/Release/AU/JE8086.component`. It does not install the AU or modify an existing Gearmulator checkout. The patched AU uses the same identifier as upstream: do not install both variants at the same time. Firmware and compiled plugins are not included.

The exact upstream commit is pinned in [`scripts/prepare.sh`](scripts/prepare.sh). The [patch](patches/gearmulator.patch) modifies Gearmulator, including its JUCE integration code, not the JUCE submodule. JUCE is obtained at the revision recorded by upstream. `just fetch` and `just patch` can be run separately. To start over, move `.work` aside and rebuild. `GEARMULATOR_URL` can point to a mirror of the pinned Gearmulator source.

The Gearmulator patch is distributed under the [GNU GPL v3](LICENSE.md). Upstream and third-party sources retain their respective licenses and notices.
