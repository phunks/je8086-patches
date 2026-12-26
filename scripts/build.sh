#!/usr/bin/env bash
set -euo pipefail

cd "$(dirname "$0")/.."
root=$PWD
source_dir="$root/.work/gearmulator"
mode=$1
config=$2

case "$config" in
    Debug|Release) ;;
    *) echo "Build configuration must be Debug or Release." >&2; exit 2 ;;
esac

if [[ $(uname -s) != Darwin ]]; then
    echo "This recipe currently builds only for macOS." >&2
    exit 1
fi

arch=$(uname -m)
jobs=${JOBS:-$(sysctl -n hw.ncpu)}
build_dir="$root/.work/build-$arch-$config"
flags=()
for synth in 88EMU CANDYVERB DIGISPACE GOLDFINGER JADE NODALRED2X NOVA OL3S OSIRUS OSTIRUS SONIQVX SXX330 VAVRA XENIA; do
    flags+=("-Dgearmulator_SYNTH_${synth}=OFF")
done
for format in CLAP VST2 VST3 LV2 Standalone; do
    flags+=("-Dgearmulator_BUILD_JUCEPLUGIN_${format}=OFF")
done

cmake -S "$source_dir" -B "$build_dir" -G 'Unix Makefiles' \
    -DCMAKE_BUILD_TYPE="$config" -DCMAKE_OSX_ARCHITECTURES="$arch" \
    -Dgearmulator_SYNTH_JE8086=ON -Dgearmulator_BUILD_JUCEPLUGIN=ON \
    -Dgearmulator_BUILD_JUCEPLUGIN_AU=ON -Dgearmulator_BUILD_FX_PLUGIN=OFF \
    -Dgearmulator_BUILD_INSTALLER=OFF -Dgearmulator_COMPONENT_DSPBRIDGE=OFF \
    -DBUILD_TESTING=ON "${flags[@]}"

case "$mode" in
    build)
        cmake --build "$build_dir" --target jeJucePlugin_AU --parallel "$jobs"
        printf 'AU: %s\n' "$source_dir/bin/plugins/$config/AU/JE8086.component"
        ;;
    test)
        cmake --build "$build_dir" --target arpeggiator_test midiLearnTest --parallel "$jobs"
        ctest --test-dir "$build_dir" -C "$config" -R '^(arpeggiator|midiLearnTests)$' --no-tests=error --output-on-failure
        ;;
    *) exit 2 ;;
esac
