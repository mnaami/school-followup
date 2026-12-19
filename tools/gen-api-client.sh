#!/usr/bin/env bash
# Regenerates app/packages/api_client from app/openapi.json (the backend's committed contract).
set -euo pipefail
cd "$(dirname "$0")/.."
rm -rf app/packages/api_client
docker run --rm --user "$(id -u):$(id -g)" -v "$PWD":/local openapitools/openapi-generator-cli:v7.10.0 generate \
  -i /local/app/openapi.json -g dart-dio -o /local/app/packages/api_client \
  --global-property apiTests=false,modelTests=false,apiDocs=false,modelDocs=false \
  --additional-properties=pubName=api_client,nullableFields=true
cd app/packages/api_client
# Generated code has unused imports (Problem/ValidationProblem etc.); keep the package's own analysis quiet.
cat > analysis_options.yaml <<'YAML'
analyzer:
  exclude:
    - test/**
    - doc/**
  errors:
    unused_import: ignore
    deprecated_member_use_from_same_package: ignore
YAML
dart pub get
dart run build_runner build -d
