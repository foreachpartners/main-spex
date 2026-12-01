#!/bin/sh
# dependencies-rules / min-release-age
#
# Each package manager the package uses must hold back versions published less
# than 7 days ago, in config committed with the project:
#   npm    min-release-age = <days>                  in .npmrc
#   pnpm   minimumReleaseAge: <minutes>              in pnpm-workspace.yaml
#   Cargo  [registry] global-min-publish-age = "<n> <unit>"  in .cargo/config.toml
# The setting is looked up in the package directory, then its parents up to the
# repository root; the nearest file that sets it wins, as the tools resolve it.
# yarn and bun packages are not checked.
#
# Runs once per package from that package's directory.
set -eu

min_seconds=$((7 * 24 * 60 * 60))
root=$(git rev-parse --show-toplevel 2>/dev/null || echo /)

# Prints the path of each file named $1 from the package directory up to the repository root, nearest first.
nearest() {
  dir=$(pwd -P)
  while :; do
    [ -f "$dir/$1" ] && echo "$dir/$1"
    if [ "$dir" = "$root" ] || [ "$dir" = / ]; then
      return 0
    fi
    dir=$(dirname "$dir")
  done
}

# Prints the value of the first file named $1 for which the awk program $2 prints one.
nearest_value() {
  for file in $(nearest "$1"); do
    value=$(awk "$2" "$file")
    if [ -n "$value" ]; then
      echo "$value"
      return 0
    fi
  done
}

# Fails with a finding at $1 unless the age $2 (seconds, or empty when unset) reaches the minimum.
require_age() {
  if [ -z "$2" ] || [ "$2" -lt "$min_seconds" ]; then
    printf '%s\t%s\n' "$1" "$3"
    status=1
  fi
}

status=0

if [ -f package.json ]; then
  if [ -n "$(nearest pnpm-workspace.yaml)$(nearest pnpm-lock.yaml)" ]; then
    minutes=$(nearest_value pnpm-workspace.yaml \
      'match($0, /^minimumReleaseAge:[ \t]*[0-9]+/) { sub(/^minimumReleaseAge:[ \t]*/, ""); print $1 + 0; exit }')
    require_age package.json "${minutes:+$((minutes * 60))}" \
      "pnpm must set minimumReleaseAge to at least 10080 (7 days, in minutes) in pnpm-workspace.yaml"
  elif [ -z "$(nearest yarn.lock)$(nearest bun.lock)$(nearest bun.lockb)" ]; then
    days=$(nearest_value .npmrc \
      'match($0, /^[ \t]*min-release-age[ \t]*=[ \t]*[0-9]+/) { sub(/^[^=]*=[ \t]*/, ""); print $1 + 0; exit }')
    require_age package.json "${days:+$((days * 24 * 60 * 60))}" \
      "npm must set min-release-age=7 (days) or more in .npmrc"
  fi
fi

if [ -f Cargo.toml ]; then
  seconds=$(nearest_value .cargo/config.toml '
    /^[ \t]*\[/ { table = $0; gsub(/[][ \t]/, "", table); next }
    (table == "registry" && /^[ \t]*global-min-publish-age[ \t]*=/) || /^[ \t]*registry\.global-min-publish-age[ \t]*=/ {
      value = $0; sub(/^[^=]*=[ \t]*"/, "", value); sub(/".*/, "", value)
      split(value, part, /[ \t]+/); unit = part[2]; sub(/s$/, "", unit)
      factor = unit == "second" ? 1 : unit == "minute" ? 60 : unit == "hour" ? 3600 : unit == "day" ? 86400 : unit == "week" ? 604800 : unit == "month" ? 2592000 : 0
      print part[1] * factor; exit
    }')
  require_age Cargo.toml "$seconds" \
    'Cargo must set global-min-publish-age = "7 days" or more under [registry] in .cargo/config.toml'
fi

exit "$status"
