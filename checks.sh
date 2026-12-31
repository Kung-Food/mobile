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

scratch=()
remove_scratch() { if [ ${#scratch[@]} -gt 0 ]; then rm -rf "${scratch[@]}"; fi; }
trap remove_scratch EXIT

# The copies of the server's files, each by its path in the server's repository.
list_server_files() {
  (cd server_files && find . -type f ! -name RELEASE ! -name '.*' | sed 's|^\./||' | sort)
}

download_server_files() { # <tag> <folder>
  local path
  while IFS= read -r path; do
    mkdir -p "$2/$(dirname "$path")"
    if ! curl -fsSL --retry 2 -o "$2/$path" "https://raw.githubusercontent.com/Kung-Food/kung-food/$1/$path"; then
      echo "Could not download $path of release $1. Check the connection and the tag." >&2
      return 1
    fi
  done < <(list_server_files)
}

copy_server_files() { # <tag>
  local holder
  mkdir -p .dart_tool
  holder=$(mktemp -d .dart_tool/server_files.XXXXXX)
  scratch+=("$holder")
  # A whole new folder first, so that a failure leaves the old one as it was.
  cp -R server_files "$holder/new"
  download_server_files "$1" "$holder/new"
  printf '%s\n' "$1" >"$holder/new/RELEASE"
  mv server_files "$holder/old"
  if ! mv "$holder/new" server_files; then
    mv "$holder/old" server_files
    return 1
  fi
}

check_server_files() {
  local folder tag path differs=0
  folder=$(mktemp -d)
  scratch+=("$folder")
  tag=$(cat server_files/RELEASE)
  download_server_files "$tag" "$folder"
  while IFS= read -r path; do
    if ! cmp -s "$folder/$path" "server_files/$path"; then
      echo "server_files/$path differs from release $tag. Run ./checks.sh copy-server-files $tag" >&2
      differs=1
    fi
  done < <(list_server_files)
  return $differs
}

generate() { # <folder>
  fvm dart tool/generate_look.dart "$1"
  fvm dart format "$1/lib/ui/generated" >/dev/null
}

check_generated() {
  local folder path differs=0
  # Inside the package, so that the formatter reads it as it reads lib.
  mkdir -p .dart_tool
  folder=$(mktemp -d .dart_tool/generated.XXXXXX)
  scratch+=("$folder")
  generate "$folder"
  for path in "$folder"/lib/ui/generated/*.dart; do
    path=${path#"$folder/"}
    if ! cmp -s "$folder/$path" "$path"; then
      echo "$path differs from what is generated, or is missing. Run ./checks.sh generate" >&2
      differs=1
    fi
  done
  for path in lib/ui/generated/*; do
    if [ -e "$path" ] && [ ! -e "$folder/$path" ]; then
      echo "$path is not generated any more. Delete it." >&2
      differs=1
    fi
  done
  return $differs
}

case "${1:-}" in
  install) install ;;
  copy-server-files)
    # Not ${2:?}: with the trap above, bash 3.2 then exits with 0.
    if [ -z "${2:-}" ]; then
      echo "Usage: ./checks.sh copy-server-files <tag>" >&2
      exit 2
    fi
    copy_server_files "$2"
    ;;
  generate) generate . ;;
  check)
    install
    check_server_files
    check_generated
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
    echo "Usage: ./checks.sh install | check | copy-server-files <tag> | generate | android | ios | needs-build <commit>" >&2
    exit 2
    ;;
esac
