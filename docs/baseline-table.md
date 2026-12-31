| fixture | verifier style | permit type | auth method | result | gas |
|---|---|---|---|---|---|
| 1 plain EOA | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | accepted | 33342 |
| 1 plain EOA | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | accepted | 66761 |
| 1 plain EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | accepted | 54792 |
| 1 plain EOA | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 35971 |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 69390 |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 57421 |
| 1 plain EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | Permit2 PermitSingle | ECDSA key | accepted | 38929 |
| 1 plain EOA | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | accepted | 72348 |
| 1 plain EOA | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | ERC-2612 permit | ECDSA key | accepted | 60379 |
| 1 plain EOA | V vouch (model) | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | accepted | 33342 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | accepted | 66761 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | accepted | 54792 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 40458 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 73877 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 61861 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 PermitSingle | ECDSA key | accepted | 38929 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | accepted | 35783 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | accepted | 72348 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | accepted | 69208 |
| 2 EIP-7702 EOA | V vouch (model) | ERC-2612 permit | ECDSA key | accepted | 60379 |
| 2 EIP-7702 EOA | V vouch (model) | ERC-2612 permit | vouch + dummy sig | accepted | 57233 |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 37877 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 71296 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 59280 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 PermitSingle | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | accepted | 35783 |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | accepted | 69208 |
| 3 ERC-1271 wallet | V vouch (model) | ERC-2612 permit | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | ERC-2612 permit | vouch + dummy sig | accepted | 57233 |
