#!/bin/bash
set -euo pipefail

sdk=$1
target=$2
framework_dir=$3
source=$4
output_dir=$5
sdk_path=$(xcrun --sdk "$sdk" --show-sdk-path)
swiftc=$(xcrun --sdk "$sdk" --find swiftc)

mkdir -p "$output_dir"
object="$output_dir/SentryKMPMetrics.o"

# Kotlin/Native doesn't search the Swift toolchain, and bundling its compatibility
# archives causes duplicate symbols with -all_load. This bridge needs neither
# Swift concurrency nor parameter packs, so disable their autolinking.
"$swiftc" -sdk "$sdk_path" -target "$target" -F "$framework_dir" \
    -module-name SentryKMPMetricsBridge -parse-as-library -O -whole-module-optimization \
    -Xfrontend -disable-autolinking-runtime-compatibility \
    -emit-object -emit-objc-header-path "$output_dir/SentryKMPMetrics.h" -o "$object" "$source"

xcrun libtool -static -o "$output_dir/libSentryKMPMetrics.a" "$object"
