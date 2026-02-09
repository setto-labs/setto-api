# Setto API

Public API definitions for the Setto Wallet platform.

This repository contains Protocol Buffer definitions and generated code for partner-facing APIs. These are the official interface specifications that external servers use to integrate with Setto Wallet.

## Services

### MerchantService

Merchant management API called by partner servers.

| RPC | Method | Endpoint | Auth |
|-----|--------|----------|------|
| CreateMerchant | POST | `/api/merchant` | Partner API Key |
| GetMerchant | GET | `/api/merchant/{merchant_id}` | Partner API Key |
| UpdateMerchant | PUT | `/api/merchant/{merchant_id}` | Partner API Key + OTT |

### PartnerService

Partner operations API.

| RPC | Method | Endpoint | Auth |
|-----|--------|----------|------|
| GetPartnerProfile | GET | `/api/partner/profile` | JWT or API Key |
| GenerateAPIKey | POST | `/api/partner/api-key` | JWT only |
| GetUserVerificationStatus | GET | `/api/partner/user/{user_id}/verification` | JWT or API Key |
| ExchangeAccountLinkToken | POST | `/api/partner/exchange-link-token` | API Key |

## Usage (Go)

```go
go get github.com/setto-labs/setto-api
```

```go
import (
    pberr "github.com/setto-labs/setto-api/gen/error"
    pb "github.com/setto-labs/setto-api/gen/service"
)
```

## Structure

```
setto-api/
├── error/          # Error enum definitions (proto)
├── service/        # gRPC service definitions (proto)
├── gen/            # Generated Go code
│   ├── error/      # Error enums (.pb.go)
│   └── service/    # gRPC stubs + Gateway (.pb.go, _grpc.pb.go, .pb.gw.go)
├── google/api/     # Google API annotations (standard)
├── proto-gen.sh    # Code generation script
├── go.mod
└── go.sum
```

## Code Generation

```bash
./proto-gen.sh
```

Requires: `protoc`, `protoc-gen-go`, `protoc-gen-go-grpc`, `protoc-gen-grpc-gateway`

## License

Copyright Setto Labs. All rights reserved.
