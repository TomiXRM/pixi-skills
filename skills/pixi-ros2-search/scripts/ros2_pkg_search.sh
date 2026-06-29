#!/usr/bin/env bash
# Fuzzy-search RoboStack ROS 2 packages installable via pixi.
# Usage: ros2_pkg_search.sh <pattern> [distro] [platform]
#   <pattern>  substring, e.g. nav2 | geometry_msgs | rmw | rviz
#              (underscores are converted to hyphens; auto-wrapped with *)
#   [distro]   default: jazzy
#   [platform] e.g. osx-arm64 | linux-64 | win-64 | linux-aarch64
#              (omit to search the current platform)
set -euo pipefail
pat="${1:-}"; distro="${2:-jazzy}"; plat="${3:-}"
if [ -z "$pat" ]; then
  echo "usage: $0 <pattern> [distro] [platform]" >&2; exit 2
fi
q="ros-${distro}-*$(printf '%s' "$pat" | tr '_' '-')*"
# --limit-packages -1 = no limit; without it pixi truncates to 5 results.
args=(-c "robostack-${distro}" -c conda-forge --limit-packages -1)
[ -n "$plat" ] && args+=(--platform "$plat")
echo "query: $q ${plat:+[platform: $plat]}"
pixi search "$q" "${args[@]}" 2>/dev/null | grep -E "^ros-${distro}-" | sort -u
