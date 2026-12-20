#!/usr/bin/env bash
# Writes the git-ignored Firebase files for one environment from the committed templates:
#   app/web/firebase-messaging-sw.js                    <- app/web/firebase-messaging-sw.template.js (web key)
#   app/android/app/src/<type>/google-services.json     <- app/android/app/google-services.template.json (Android key)
#     dev  -> src/debug and src/profile      prod -> src/release
# Keys come from the environment variables FIREBASE_WEB_API_KEY / FIREBASE_ANDROID_API_KEY when set (CI),
# otherwise from app/env/firebase.<env>.json (git-ignored; same file as --dart-define-from-file).
# A missing key is not an error: the files are written with an empty key and push stays off in that build.
# Key values are never printed.
#
# Usage: tools/prepare-firebase.sh <dev|prod>
set -euo pipefail

env_name="${1:-}"
case "$env_name" in
  dev) build_types=(debug profile) ;;
  prod) build_types=(release) ;;
  *) echo "usage: $0 <dev|prod>" >&2; exit 64 ;;
esac

app_dir="$(cd "$(dirname "$0")/../app" && pwd)"
env_file="$app_dir/env/firebase.$env_name.json"

FIREBASE_ENV_FILE="$env_file" APP_DIR="$app_dir" BUILD_TYPES="${build_types[*]}" ENV_NAME="$env_name" python3 -I - <<'PY'
import json, os, re, sys

app = os.environ["APP_DIR"]
env_file = os.environ["FIREBASE_ENV_FILE"]
env_name = os.environ["ENV_NAME"]
names = ("FIREBASE_WEB_API_KEY", "FIREBASE_ANDROID_API_KEY")

from_file = {}
if os.path.isfile(env_file):
    try:
        with open(env_file, encoding="utf-8") as f:
            from_file = json.load(f)
    except ValueError as e:
        sys.exit(f"prepare-firebase: {env_file} is not valid JSON ({e.__class__.__name__})")
    if not isinstance(from_file, dict):
        sys.exit(f"prepare-firebase: {env_file} must be a JSON object")

keys, sources = {}, {}
for name in names:
    value, source = os.environ.get(name, ""), "environment"
    if not value:
        value, source = str(from_file.get(name, "") or ""), os.path.relpath(env_file, os.path.dirname(app))
    value = value.strip()
    # API keys are URL-safe base64; anything else would break the generated JS/JSON.
    if value and not re.fullmatch(r"[A-Za-z0-9_-]+", value):
        sys.exit(f"prepare-firebase: {name} has unexpected characters")
    keys[name] = value
    sources[name] = source if value else None

def render(template, placeholder, value):
    with open(template, encoding="utf-8") as f:
        text = f.read()
    if placeholder not in text:
        sys.exit(f"prepare-firebase: {placeholder} not found in {template}")
    return text.replace(placeholder, value)

def write(path, text):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, "w", encoding="utf-8") as f:
        f.write(text)
    print(f"prepare-firebase: wrote {os.path.relpath(path, os.path.dirname(app))}")

web = keys["FIREBASE_WEB_API_KEY"]
write(os.path.join(app, "web", "firebase-messaging-sw.js"),
      render(os.path.join(app, "web", "firebase-messaging-sw.template.js"), "__FIREBASE_WEB_API_KEY__", web))

android = keys["FIREBASE_ANDROID_API_KEY"]
gs = render(os.path.join(app, "android", "app", "google-services.template.json"), "__FIREBASE_ANDROID_API_KEY__", android)
for build_type in os.environ["BUILD_TYPES"].split():
    write(os.path.join(app, "android", "app", "src", build_type, "google-services.json"), gs)

for name in names:
    if sources[name]:
        print(f"prepare-firebase: {env_name}: {name} set (from {sources[name]})")
    else:
        print(f"prepare-firebase: {env_name}: {name} NOT set: written empty, push is disabled in this build")
PY
