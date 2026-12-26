#!/bin/bash
# Tests are stepped through in a viewer that isn't in the published
# lamdera/program-test yet. This builds it from the fork, once for each version,
# in a cache that every checkout on this computer shares. Nothing else on the
# computer uses it, and neither does a deploy.
#
# scripts/test and scripts/live run this first. To work on the viewer itself,
# point them at a checkout of the fork:
#
#     PROGRAM_TEST=~/src/program-test scripts/live

set -euo pipefail

REPO=https://github.com/dillonkearns/program-test.git
COMMIT=3df316de4431c832d25a17e95dcb8f2e9a4dbc97

VERSION=3.0.0
ELM_VERSION=0.19.3
APP="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
CACHE="${XDG_CACHE_HOME:-$HOME/.cache}/yarrcade/program-test"

for tool in lamdera elm-test git zip shasum; do
    command -v "$tool" >/dev/null || { echo "This needs $tool, which isn't installed." >&2; exit 1; }
done

if [ -n "${PROGRAM_TEST:-}" ]; then
    PROGRAM_TEST="$(cd "$PROGRAM_TEST" && pwd)"
    # Any edit makes a new build, in place of the last one.
    BUILD="local-$(cd "$PROGRAM_TEST" && find src elm.json -type f -print0 | sort -z | xargs -0 shasum | shasum | cut -c1-12)"
else
    BUILD="$COMMIT"
fi

build() {
    local work="$CACHE/building-$$"
    local package="$work/overrides/packages/lamdera/program-test"
    trap "rm -rf '${work:?}'" EXIT
    mkdir -p "$package/$VERSION" "$work/elm-home/$ELM_VERSION" "$work/source"

    if [ -n "${PROGRAM_TEST:-}" ]; then
        cp -R "$PROGRAM_TEST/src" "$PROGRAM_TEST/elm.json" "$PROGRAM_TEST/LICENSE" "$PROGRAM_TEST/README.md" "$work/source/"
    else
        git -C "$work/source" init -q
        git -C "$work/source" fetch -q --depth 1 "$REPO" "$COMMIT"
        git -C "$work/source" -c advice.detachedHead=false checkout -q FETCH_HEAD
    fi
    cp -R "$work/source/src" "$work/source/elm.json" "$work/source/LICENSE" "$work/source/README.md" "$package/$VERSION/"

    # Start from the packages that are already here, so there's little to
    # download. On a Mac the copy takes no space.
    if [ -d "$HOME/.elm/$ELM_VERSION/packages" ]; then
        cp -cR "$HOME/.elm/$ELM_VERSION/packages" "$work/elm-home/$ELM_VERSION/" 2>/dev/null ||
            cp -R "$HOME/.elm/$ELM_VERSION/packages" "$work/elm-home/$ELM_VERSION/"
        rm -rf "$work/elm-home/$ELM_VERSION/packages/lamdera/program-test"
    fi

    export ELM_HOME="$work/elm-home"
    (cd "$package/$VERSION" && lamdera make && rm -rf elm-stuff)
    (cd "$package" && zip -qr pack.zip "$VERSION/")
    echo "{\"url\":\"https://static.lamdera.com/r/lamdera/program-test/pack.zip\",\"hash\":\"$(shasum "$package/pack.zip" | cut -d' ' -f1)\"}" >"$package/$VERSION/endpoint.json"

    # Have the compiler install it, so that elm-test finds it ready.
    mkdir "$work/app"
    cp "$APP/elm.json" "$work/app/"
    mkdir "$work/app/src"
    printf 'module Viewer exposing (main)\n\nimport Effect.Test\nimport Html\n\n\nmain : Html.Html msg\nmain =\n    Html.text (Debug.toString Effect.Test.viewer)\n' >"$work/app/src/Viewer.elm"
    # Without LDEBUG, the compiler ignores LOVR.
    (cd "$work/app" && LDEBUG=1 EXPERIMENTAL=1 LOVR="$work/overrides" lamdera make src/Viewer.elm --output=/dev/null)
    cmp -s "$work/source/src/Effect/Test.elm" "$ELM_HOME/$ELM_VERSION/packages/lamdera/program-test/$VERSION/src/Effect/Test.elm" ||
        { echo "The compiler installed the published version of program-test, not this one." >&2; exit 1; }

    rm -rf "$work/app" "$work/source"
    if [ -n "${PROGRAM_TEST:-}" ]; then rm -rf "$CACHE"/local-*; fi
    # Another checkout may have finished the same build in the meantime.
    [ -d "$CACHE/$BUILD" ] || mv "$work" "$CACHE/$BUILD"
    trap - EXIT
    rm -rf "$work"
}

if [ ! -d "$CACHE/$BUILD" ]; then
    echo "Building the test viewer ($BUILD). This only happens once for each version."
    mkdir -p "$CACHE"
    log="$(mktemp)"
    # In the background, because bash ignores errors inside anything it checks.
    build >"$log" 2>&1 &
    if ! wait $!; then
        cat "$log" >&2
        exit 1
    fi
fi

# What has been compiled here remembers the packages it was compiled with, and
# plain lamdera commands leave the published version behind.
compiled="$APP/elm-stuff"
stale=no
[ "$(cat "$compiled/program-test-build" 2>/dev/null)" = "$BUILD" ] || stale=yes
while IFS= read -r objects; do
    LC_ALL=C grep -qa ViewerFrame "$objects" || stale=yes
done < <(find "$compiled" -name o.dat 2>/dev/null)
if [ "$stale" = yes ]; then
    rm -rf "$compiled/generated-code" "$compiled"/lamdera-*
    mkdir -p "$compiled"
    echo "$BUILD" >"$compiled/program-test-build"
fi

export ELM_HOME="$CACHE/$BUILD/elm-home"
cd "$APP"
