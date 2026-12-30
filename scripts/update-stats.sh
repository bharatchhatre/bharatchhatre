#!/usr/bin/env bash
# Generates assets/stats.svg from public GitHub data. Runs inside GitHub Actions.
set -euo pipefail
USER_NAME="bharatchhatre"

profile=$(gh api "users/${USER_NAME}")
repos=$(echo "$profile" | jq -r '.public_repos')
followers=$(echo "$profile" | jq -r '.followers')
following=$(echo "$profile" | jq -r '.following')
stars=$(gh api --paginate "users/${USER_NAME}/repos?per_page=100" \
  --jq '.[] | select(.fork|not) | .stargazers_count' | awk '{s+=$1} END{print s+0}')
updated=$(date -u +"%d %b %Y")

cat > assets/stats.svg <<SVG
<svg xmlns="http://www.w3.org/2000/svg" width="860" height="170" viewBox="0 0 860 170">
  <defs>
    <linearGradient id="g" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#0d1117"/><stop offset="100%" stop-color="#161b2e"/>
    </linearGradient>
  </defs>
  <rect width="860" height="170" rx="14" fill="url(#g)" stroke="#30363d"/>
  <g font-family="Segoe UI, Helvetica, Arial, sans-serif" text-anchor="middle">
    <g>
      <text x="107" y="85" font-size="40" font-weight="700" fill="#58a6ff">${repos}</text>
      <text x="107" y="115" font-size="14" fill="#8b949e">Public repos</text>
    </g>
    <g>
      <text x="322" y="85" font-size="40" font-weight="700" fill="#bc8cff">${stars}</text>
      <text x="322" y="115" font-size="14" fill="#8b949e">Total stars</text>
    </g>
    <g>
      <text x="537" y="85" font-size="40" font-weight="700" fill="#3fb950">${followers}</text>
      <text x="537" y="115" font-size="14" fill="#8b949e">Followers</text>
    </g>
    <g>
      <text x="752" y="85" font-size="40" font-weight="700" fill="#d29922">${following}</text>
      <text x="752" y="115" font-size="14" fill="#8b949e">Following</text>
    </g>
  </g>
  <text x="430" y="152" font-family="Consolas, monospace" font-size="11" fill="#6e7681" text-anchor="middle">updated ${updated}</text>
</svg>
SVG
echo "stats: repos=${repos} stars=${stars} followers=${followers} following=${following}"
