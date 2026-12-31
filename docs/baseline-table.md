| fixture | verifier style | permit type | auth method | result | gas |
|---|---|---|---|---|---|
| 1 plain EOA | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | accepted | 57615 |
| 1 plain EOA | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | accepted | 91066 |
| 1 plain EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | accepted | 78129 |
| 1 plain EOA | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 60257 |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 93731 |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 80776 |
| 1 plain EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | Permit2 PermitSingle | ECDSA key | accepted | 57769 |
| 1 plain EOA | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | accepted | 91231 |
| 1 plain EOA | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | ERC-2612 permit | ECDSA key | accepted | 78267 |
| 1 plain EOA | V vouch (model) | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | accepted | 57692 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | accepted | 91165 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | accepted | 78191 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 64769 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 98229 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 85287 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 PermitSingle | ECDSA key | accepted | 57890 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | accepted | 59620 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | accepted | 91348 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | accepted | 93084 |
| 2 EIP-7702 EOA | V vouch (model) | ERC-2612 permit | ECDSA key | accepted | 78348 |
| 2 EIP-7702 EOA | V vouch (model) | ERC-2612 permit | vouch + dummy sig | accepted | 80076 |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 62342 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 95796 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 82808 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 PermitSingle | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | accepted | 59794 |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | accepted | 93250 |
| 3 ERC-1271 wallet | V vouch (model) | ERC-2612 permit | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | ERC-2612 permit | vouch + dummy sig | accepted | 80190 |
