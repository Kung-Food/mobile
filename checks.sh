#!/usr/bin/env bash
# Every check and build of the app. CI and local runs both call this.
set -euo pipefail
cd "$(dirname "$0")"

install() {
  fvm --fvm-skip-input install --skip-pub-get
  local before
  before=$(cat pubspec.lock)
  # --enforce-lockfile passes a package that only moved from transitive to direct.
  fvm flutter pub get
  if [ "$(cat pubspec.lock)" != "$before" ]; then
    echo "pub get changed pubspec.lock. Read its messages above and check the change before you commit it." >&2
    exit 1
  fi
}

case "${1:-}" in
  install) install ;;
  check)
    install
    git ls-files -z --cached --others --exclude-standard '*.dart' | xargs -0 fvm dart format --output=none --set-exit-if-changed
    fvm flutter analyze --no-pub --fatal-infos
    fvm flutter test --no-pub
    ;;
  android)
    install
    fvm flutter build appbundle --release --no-pub
    ;;
  ios)
    install
    fvm flutter build ios --release --no-codesign --no-pub
    ;;
  needs-build)
    # Without a list of changes, or with an empty one, the answer is true.
    documents='^(doc/|\.claude/|LICENSE|[^/]*\.md$)'
    changes=$(git diff --name-only --no-renames "${2:-}" HEAD) || changes=''
    if [ -n "$changes" ] && ! grep -qvE "$documents" <<<"$changes"; then echo false; else echo true; fi
    ;;
  *)
    echo "Usage: ./checks.sh install | check | android | ios | needs-build <commit>" >&2
    exit 2
    ;;
esac
