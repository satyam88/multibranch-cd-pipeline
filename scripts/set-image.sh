#!/usr/bin/env bash
# Writes an image tag and digest into one environment.
# Usage: ./scripts/set-image.sh <dev|pre-prod|prod> <tag> <digest>
set -euo pipefail

env_name=$1
export TAG=$2 DIGEST=$3
file="$(dirname "$0")/../environments/${env_name}/values.yaml"

[[ -f $file ]] || { echo "Unknown environment: ${env_name}" >&2; exit 1; }
[[ $TAG =~ ^sha-[0-9a-f]{40}$ ]] || { echo "Not a valid tag: ${TAG}" >&2; exit 1; }
[[ $DIGEST =~ ^sha256:[0-9a-f]{64}$ ]] || { echo "Not a valid digest: ${DIGEST}" >&2; exit 1; }

yq -i '.image.tag = strenv(TAG) | .image.digest = strenv(DIGEST)' "$file"
echo "${env_name} now uses ${TAG} (${DIGEST})"
