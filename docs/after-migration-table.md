| fixture | verifier style | permit type | auth method | result | gas |
|---|---|---|---|---|---|
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | old ECDSA key, signed before migration | accepted | 33342 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | old ECDSA key, signed before migration | accepted | 66761 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | old ECDSA key, signed before migration | accepted | 54792 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | accepted | 54832 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 60518 |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 93933 |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 81957 |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 35783 |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 69208 |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 57233 |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 57273 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | old ECDSA key, signed before migration | accepted | 33342 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | old ECDSA key, signed before migration | accepted | 66761 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | old ECDSA key, signed before migration | accepted | 54792 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | accepted | 54832 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 60518 |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 93933 |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 81957 |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 35783 |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 69208 |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 57233 |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 57273 |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 60518 |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 93933 |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 81957 |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 35783 |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 69208 |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 57233 |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 57273 |
| 4 PQ default account | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 60518 |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 93933 |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 81957 |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 35783 |
| 4 PQ default account | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 69208 |
| 4 PQ default account | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 57233 |
| 4 PQ default account | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 57273 |
