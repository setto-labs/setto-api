#!/bin/bash
# setto-api: Proto 코드 생성 스크립트
# 사용법: ./proto-gen.sh

set -e

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROTO_DIR="$SCRIPT_DIR"
OUT_DIR="$SCRIPT_DIR/gen"

GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo "=========================================="
echo "setto-api: Proto 코드 생성"
echo "=========================================="

# 1. 도구 확인
echo ""
echo "1. 도구 확인"
echo "────────────"

MISSING=0
command -v protoc &> /dev/null && echo -e "${GREEN}✓${NC} protoc" || { echo -e "${YELLOW}✗${NC} protoc 설치 필요"; MISSING=1; }

[ -f "$(go env GOPATH)/bin/protoc-gen-go" ] || { echo -e "${YELLOW}→${NC} protoc-gen-go 설치 중..."; go install google.golang.org/protobuf/cmd/protoc-gen-go@latest; }
echo -e "${GREEN}✓${NC} protoc-gen-go"

[ -f "$(go env GOPATH)/bin/protoc-gen-go-grpc" ] || { echo -e "${YELLOW}→${NC} protoc-gen-go-grpc 설치 중..."; go install google.golang.org/grpc/cmd/protoc-gen-go-grpc@latest; }
echo -e "${GREEN}✓${NC} protoc-gen-go-grpc"

[ -f "$(go env GOPATH)/bin/protoc-gen-grpc-gateway" ] || { echo -e "${YELLOW}→${NC} protoc-gen-grpc-gateway 설치 중..."; go install github.com/grpc-ecosystem/grpc-gateway/v2/protoc-gen-grpc-gateway@latest; }
echo -e "${GREEN}✓${NC} protoc-gen-grpc-gateway"

[ $MISSING -eq 1 ] && { echo "protoc 설치: brew install protobuf (macOS) / apt install protobuf-compiler (Linux)"; exit 1; }

export PATH="$PATH:$(go env GOPATH)/bin"

# 2. 출력 디렉토리
echo ""
echo "2. 디렉토리 준비"
echo "────────────────"
mkdir -p "$OUT_DIR/error" "$OUT_DIR/service"
echo -e "${GREEN}✓${NC} 출력 디렉토리 준비 완료"

# 3. Error protos
echo ""
echo "3. Error protos 생성"
echo "────────────────────"
for proto in "$PROTO_DIR"/error/*.proto; do
  echo "  → $(basename "$proto")"
  protoc \
    --proto_path="$PROTO_DIR" \
    --go_out="$OUT_DIR" \
    --go_opt=module=github.com/setto-labs/setto-api/gen \
    "$proto"
done
echo -e "${GREEN}✓${NC} Error protos 완료"

# 4. Service protos (gRPC + gRPC-Gateway)
echo ""
echo "4. Service protos 생성 (gRPC + Gateway)"
echo "───────────────────────────────────────"
for proto in "$PROTO_DIR"/service/*.proto; do
  echo "  → $(basename "$proto")"
  protoc \
    --proto_path="$PROTO_DIR" \
    --go_out="$OUT_DIR" \
    --go_opt=module=github.com/setto-labs/setto-api/gen \
    --go-grpc_out="$OUT_DIR" \
    --go-grpc_opt=module=github.com/setto-labs/setto-api/gen \
    --grpc-gateway_out="$OUT_DIR" \
    --grpc-gateway_opt=module=github.com/setto-labs/setto-api/gen \
    --grpc-gateway_opt=generate_unbound_methods=true \
    "$proto"
done
echo -e "${GREEN}✓${NC} Service protos 완료"

echo ""
echo "=========================================="
echo -e "${GREEN}Proto 생성 완료!${NC}"
echo "=========================================="
echo ""
echo "생성된 파일:"
find "$OUT_DIR" -name "*.go" -type f | sort
