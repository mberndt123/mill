#!/usr/bin/env bash
# Prints what ~/.cache/coursier consists of, grouped by artifact (without version) and by
# downloaded archive, both for the whole cache and for what this job added after the restore.
set -u
marker="$1"
cd ~/.cache/coursier || exit 0

group() {
  awk '{
    size = $1; path = $2; n = split(path, c, "/"); key = ""
    if (c[2] == "arc") {
      for (i = 2; i <= n; i++) { key = key "/" c[i]; if (c[i] ~ /\.(tar\.gz|tgz|zip|tar\.xz|tar)$/) break }
    } else {
      for (i = 2; i <= n - 2; i++) key = key "/" c[i]
    }
    sum[key] += size; total += size
  }
  END {
    printf "%8.0f MB  TOTAL\n", total / 1e6
    for (k in sum) printf "%8.0f MB  %s\n", sum[k] / 1e6, k
  }' | sort -rn | head -60
}

echo "::group::Whole coursier cache"
du -sh . v1 arc 2>/dev/null
find . -type f -printf '%s %p\n' | group
echo "::endgroup::"

echo "::group::Added by this job"
find . -type f -newer "$marker" -printf '%s %p\n' | group
echo "::endgroup::"

echo "::group::~/.cache/mill"
du -h -d 2 ~/.cache/mill 2>/dev/null | sort -rh | head -20
echo "::endgroup::"
