#!/bin/bash
set -euo pipefail

if [ -z "${SIMULATOR_UDID:-}" ]; then
  echo "Set SIMULATOR_UDID to a booted iOS Simulator device." >&2
  exit 2
fi
if [ -z "${SCREENSHOT_DEVICE_LABEL:-}" ]; then
  echo "Set SCREENSHOT_DEVICE_LABEL to iphone-17-pro, ipad-13-inch, duo-outer, or duo-inner." >&2
  exit 2
fi

repository_root="$(cd "$(dirname "$0")/.." && pwd)"
derived_data_path="${DERIVED_DATA_PATH:-${TMPDIR:-/tmp}/PhoneticAppStoreScreenshotsDerivedData}"
output_directory="${SCREENSHOT_OUTPUT_DIR:-$repository_root/fastlane/screenshots/ios/en-US}"
device_label="${SCREENSHOT_DEVICE_LABEL:-simulator}"
bundle_identifier="com.iAugus.Phonetic"
app_path="${APP_PATH:-$derived_data_path/Build/Products/Debug-iphonesimulator/Phonetic.app}"

default_display=""
allow_rotated_dimensions=0
case "$device_label" in
  iphone-17-pro) expected_width=1206; expected_height=2622 ;;
  ipad-13-inch) expected_width=2064; expected_height=2752 ;;
  duo-outer) expected_width=1398; expected_height=2034; default_display="primary" ;;
  duo-inner) expected_width=2853; expected_height=2007; default_display="primary-1"; allow_rotated_dimensions=1 ;;
  *) echo "Unsupported SCREENSHOT_DEVICE_LABEL: $device_label" >&2; exit 2 ;;
esac
screenshot_display="${SCREENSHOT_DISPLAY:-$default_display}"

if [ -z "${APP_PATH:-}" ]; then
  xcodebuild \
    -project "$repository_root/Phonetic.xcodeproj" \
    -scheme Phonetic \
    -configuration Debug \
    -destination "generic/platform=iOS Simulator" \
    -derivedDataPath "$derived_data_path" \
    CODE_SIGNING_ALLOWED=NO \
    build
fi

if [ ! -d "$app_path" ]; then
  echo "Built app not found at $app_path" >&2
  exit 2
fi

xcrun simctl install "$SIMULATOR_UDID" "$app_path"
xcrun simctl privacy "$SIMULATOR_UDID" grant contacts "$bundle_identifier"
xcrun simctl ui "$SIMULATOR_UDID" appearance dark
xcrun simctl spawn "$SIMULATOR_UDID" defaults write -globalDomain AppleLanguages -array en-US
xcrun simctl spawn "$SIMULATOR_UDID" defaults write -globalDomain AppleLocale en_US
xcrun simctl status_bar "$SIMULATOR_UDID" override \
  --time 9:41 \
  --dataNetwork wifi \
  --wifiBars 3 \
  --cellularMode active \
  --cellularBars 4 \
  --batteryState charged \
  --batteryLevel 100

mkdir -p "$output_directory"
index=1
for screen in home contacts search edit polyphonic whitelist; do
  xcrun simctl terminate "$SIMULATOR_UDID" "$bundle_identifier" >/dev/null 2>&1 || true
  xcrun simctl launch --terminate-running-process "$SIMULATOR_UDID" "$bundle_identifier" \
    -app-store-screenshots "--app-store-screen=$screen"
  sleep "${SCREENSHOT_WAIT_SECONDS:-4}"
  screenshot_path="$output_directory/$(printf '%02d' "$index")-$screen-$device_label.png"
  if [ -n "$screenshot_display" ]; then
    xcrun simctl io "$SIMULATOR_UDID" screenshot --display "$screenshot_display" --mask ignored "$screenshot_path"
  else
    xcrun simctl io "$SIMULATOR_UDID" screenshot --mask ignored "$screenshot_path"
  fi
  python3 - "$screenshot_path" "$expected_width" "$expected_height" "$allow_rotated_dimensions" <<'PY'
import struct
import sys
from PIL import Image

path, expected_width, expected_height, allow_rotated = sys.argv[1], int(sys.argv[2]), int(sys.argv[3]), sys.argv[4] == "1"
with Image.open(path) as screenshot:
    if "A" in screenshot.getbands() and screenshot.getchannel("A").getextrema() != (255, 255):
        raise SystemExit("Screenshot contains transparent pixels")
    screenshot.convert("RGB").save(path)

with open(path, "rb") as image:
    header = image.read(29)
if header[:8] != b"\x89PNG\r\n\x1a\n" or header[12:16] != b"IHDR":
    raise SystemExit(f"Not a PNG screenshot: {path}")
width, height = struct.unpack(">II", header[16:24])
color_type = header[25]
has_alpha = color_type in (4, 6)
print(f"{path}: {width}x{height}, alpha={has_alpha}")
valid_dimensions = {(expected_width, expected_height)}
if allow_rotated:
    valid_dimensions.add((expected_height, expected_width))
if (width, height) not in valid_dimensions:
    expected_desc = " or ".join(f"{w}x{h}" for w, h in sorted(valid_dimensions))
    raise SystemExit(f"Expected {expected_desc} pixels")
if has_alpha:
    raise SystemExit("App Store screenshots must not include an alpha channel")
PY
  index=$((index + 1))
done
