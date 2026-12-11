#!/bin/bash -e

ID_BASE="7.0-Release";

function bundle() {
    id="$ID_BASE-$1";
    url="$2";
    sha256="$3";
    arch="$4";
    prefix="$5";
    artifacts_path="artifacts/$id";
    output_dir="archives/$id";
    shift 5;

    sha256_file="$output_dir/sha256";
    sdk_file="$output_dir/sdk.tar.gz";

    mkdir -p "$output_dir";
    if [ ! -f "$sha256_file" ] || [ "$(tr -d '\n' < "$sha256_file" | wc -c - | cut -d ' ' -f 1)" -ne 64 ]
    then
        echo "Downloading SHA-256 file";
        wget -O "$sha256_file" "$sha256";
    fi
    if [ ! -f "$sdk_file" ]
    then
        echo "Downloading SDK archive";
        wget -O "$sdk_file" "$url"
    fi
    if [ "$(sha256sum "$sdk_file" | cut -d ' ' -f 1)" != "$(tr -d '\n' < "$sha256_file")" ]
    then
        echo "SHA-256 doesn't match! Check the SDK zip.";
        exit 1;
    fi

    mkdir -p "$artifacts_path";
    for platform in "$@"; do
        path="$prefix/$platform/native-$platform-$arch-26.0.0.38-Beta.zip";
        target="$artifacts_path/$path";
        target_dir="$(dirname "$target")";
        target_name="$(basename "$target")";
        sha256_file_out="$target.sha256";

        mkdir -p "$target_dir";

        if [ ! -f "$target" ]; then
            echo "Extracting $path";
            tar -xzf "$sdk_file" -C "$artifacts_path" -- "$path";
        fi

        if [ ! -f "$sha256_file_out" ]; then
            echo "Generating SHA-256 for $path";
            ( cd "$target_dir"; sha256sum "$target_name" > "$target_name.sha256"; );
        fi
    done
}

bundle windows-linux \
    "https://repo.huaweicloud.com/openharmony/os/7.0-Release/ohos-sdk-windows_linux-public.tar.gz" \
    "https://repo.huaweicloud.com/openharmony/os/7.0-Release/ohos-sdk-windows_linux-public.tar.gz.sha256" \
    "x64" \
    "ohos-sdk" \
    {linux,ohos,windows};
bundle mac \
    "https://repo.huaweicloud.com/openharmony/os/7.0-Release/ohos-sdk-mac-public.tar.gz" \
    "https://repo.huaweicloud.com/openharmony/os/7.0-Release/ohos-sdk-mac-public.tar.gz.sha256" \
    "x64" \
    "sdk/packages/ohos-sdk" \
    darwin;
bundle mac-arm64 \
    "https://repo.huaweicloud.com/openharmony/os/7.0-Release/L2-SDK-MAC-M1-PUBLIC.tar.gz" \
    "https://repo.huaweicloud.com/openharmony/os/7.0-Release/L2-SDK-MAC-M1-PUBLIC.tar.gz.sha256" \
    "arm64" \
    "sdk/packages/ohos-sdk" \
    darwin;
