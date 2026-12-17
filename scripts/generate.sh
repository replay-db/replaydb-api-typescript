#!/usr/bin/env bash
# Regeneriert src/replaydb.ts aus proto/replaydb.proto.
# Voraussetzungen: protoc im PATH, npm install (ts-proto).
set -euo pipefail
cd "$(dirname "$0")/.."

protoc -I proto \
  --plugin=protoc-gen-ts_proto=./node_modules/.bin/protoc-gen-ts_proto \
  --ts_proto_out=src \
  --ts_proto_opt=outputServices=grpc-js \
  --ts_proto_opt=esModuleInterop=true \
  replaydb.proto
