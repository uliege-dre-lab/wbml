#!/usr/bin/env bash
set -euo pipefail

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT_DIR"

echo "::group::Building Widoco"
START_TIME=$SECONDS
mvn -f Widoco/pom.xml package -DskipTests
ELAPSED=$((SECONDS - START_TIME))
echo "::endgroup::"
echo "✓ Building Widoco completed in ${ELAPSED}s"

WID_JAR=$(ls Widoco/JAR/widoco*.jar | head -n 1)
if [ -z "$WID_JAR" ]; then
  echo "Widoco jar not found in Widoco/JAR" >&2
  exit 1
fi

echo "Using Widoco jar: $WID_JAR"

echo "::group::Generating WBML documentation"
START_TIME=$SECONDS
java -jar "$WID_JAR" \
  -rewriteAll \
  -ontFile wbml.ttl \
  -outFolder site/wbml \
  -excludeProvenance \
  -webVowl \
  -getOntologyMetadata \
  -licensius \
  -noPlaceHolderText \
  -uniteSections
ELAPSED=$((SECONDS - START_TIME))
echo "::endgroup::"
echo "✓ Generating WBML documentation completed in ${ELAPSED}s"

echo "::group::Generating WBINT documentation"
START_TIME=$SECONDS
java -jar "$WID_JAR" \
  -rewriteAll \
  -ontFile wbint.ttl \
  -outFolder site/wbint \
  -excludeProvenance \
  -webVowl \
  -getOntologyMetadata \
  -licensius \
  -noPlaceHolderText \
  -uniteSections
ELAPSED=$((SECONDS - START_TIME))
echo "::endgroup::"
echo "✓ Generating WBINT documentation completed in ${ELAPSED}s"

echo "Done. Site available in ./site"