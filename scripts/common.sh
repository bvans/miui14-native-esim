#!/usr/bin/env bash
# Shared Android SDK detection and APK signing helpers for local and CI builds.

detect_android_sdk() {
    local sdk=""
    for candidate in \
        "${ANDROID_SDK_ROOT:-}" \
        "${ANDROID_HOME:-}" \
        "$HOME/Android/Sdk" \
        "/usr/local/lib/android/sdk" \
        "/opt/android-sdk"; do
        if [ -n "$candidate" ] && [ -d "$candidate/build-tools" ] && [ -d "$candidate/platforms" ]; then
            sdk="$candidate"
            break
        fi
    done

    if [ -z "$sdk" ]; then
        echo "ERROR: Android SDK not found. Set ANDROID_HOME or ANDROID_SDK_ROOT." >&2
        exit 1
    fi
    ANDROID_SDK="$sdk"

    # Pick the newest build-tools version containing aapt2, d8, zipalign, and apksigner.
    if [ -z "${BUILD_TOOLS:-}" ]; then
        local dir
        while IFS= read -r dir; do
            if [ -x "$dir/aapt2" ] && [ -x "$dir/d8" ] && [ -x "$dir/zipalign" ] && [ -x "$dir/apksigner" ]; then
                BUILD_TOOLS="$dir"
                break
            fi
        done < <(find "$ANDROID_SDK/build-tools" -mindepth 1 -maxdepth 1 -type d 2>/dev/null | sort -V -r)
    fi
    if [ -z "${BUILD_TOOLS:-}" ] || [ ! -x "$BUILD_TOOLS/aapt2" ]; then
        echo "ERROR: No suitable Android build-tools directory found under $ANDROID_SDK/build-tools" >&2
        exit 1
    fi

    # Pick the newest android.jar with API level >= 33.
    if [ -z "${ANDROID_JAR:-}" ]; then
        local jar api
        while IFS= read -r jar; do
            api="$(basename "$(dirname "$jar")" | sed -E 's/^android-([0-9]+).*/\1/')"
            if [ -n "$api" ] && [ "$api" -ge 33 ] 2>/dev/null; then
                ANDROID_JAR="$jar"
                break
            fi
        done < <(find "$ANDROID_SDK/platforms" -mindepth 2 -maxdepth 2 -name android.jar -type f 2>/dev/null | sort -V -r)
    fi
    if [ -z "${ANDROID_JAR:-}" ] || [ ! -f "$ANDROID_JAR" ]; then
        echo "ERROR: No Android platform jar (API >= 33) found under $ANDROID_SDK/platforms" >&2
        exit 1
    fi

    export ANDROID_SDK BUILD_TOOLS ANDROID_JAR
}

resolve_signing_keystore() {
    local fallback_dir="$1"
    mkdir -p "$fallback_dir"

    KEYSTORE_PATH="${KEYSTORE_PATH:-$fallback_dir/ephemeral-release.jks}"
    KEYSTORE_PASSWORD="${KEYSTORE_PASSWORD:-android-ephemeral}"
    KEY_ALIAS="${KEY_ALIAS:-miui-esim-bridge}"
    KEY_PASSWORD="${KEY_PASSWORD:-$KEYSTORE_PASSWORD}"

    if [ ! -f "$KEYSTORE_PATH" ]; then
        echo "Generating signing keystore at $KEYSTORE_PATH (alias=$KEY_ALIAS)"
        keytool -genkeypair -noprompt \
            -keystore "$KEYSTORE_PATH" \
            -storepass "$KEYSTORE_PASSWORD" \
            -keypass "$KEY_PASSWORD" \
            -alias "$KEY_ALIAS" \
            -keyalg RSA -keysize 2048 -validity 10000 \
            -dname "CN=MIUI Native eSIM Bridge, O=bvans, C=CN" >/dev/null 2>&1
    fi

    export KEYSTORE_PATH KEYSTORE_PASSWORD KEY_ALIAS KEY_PASSWORD
}
