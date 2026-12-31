| fixture | verifier style | permit type | auth method | result | gas |
|---|---|---|---|---|---|
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | old ECDSA key, signed before migration | accepted | 57644 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | old ECDSA key, signed before migration | accepted | 91078 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | old ECDSA key, signed before migration | accepted | 78159 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | accepted | 78472 |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 117574 |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 152568 |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 142746 |
| 1 plain EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 59545 |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 92997 |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 80060 |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 1 plain EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 80373 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | old ECDSA key, signed before migration | accepted | 57632 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | old ECDSA key, signed before migration | accepted | 91090 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | old ECDSA key, signed before migration | accepted | 78159 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | accepted | 78472 |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 137409 |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 172618 |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 163286 |
| 2 EIP-7702 EOA -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 59545 |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 92997 |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 80060 |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 2 EIP-7702 EOA -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 80373 |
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
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 161324 |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 196771 |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 187909 |
| 3 ERC-1271 wallet -> PQ | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 PermitSingle | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 59545 |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 SignatureTransfer | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 92997 |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 80060 |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | old ECDSA key, signed before migration | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 3 ERC-1271 wallet -> PQ | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 80373 |
| 4 PQ default account | L legacy ECRECOVER | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ sig via ERC-1271 | accepted | 185419 |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 PermitSingle | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ sig via ERC-1271 | accepted | 220639 |
| 4 PQ default account | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | accepted | 210269 |
| 4 PQ default account | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | rejected | n/a |
| 4 PQ default account | V vouch (model) | Permit2 PermitSingle | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | Permit2 PermitSingle | PQ vouch + dummy sig | accepted | 59545 |
| 4 PQ default account | V vouch (model) | Permit2 SignatureTransfer | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | Permit2 SignatureTransfer | PQ vouch + dummy sig | accepted | 92997 |
| 4 PQ default account | V vouch (model) | ERC-2612 permit | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | ERC-2612 permit | PQ vouch + dummy sig | accepted | 80060 |
| 4 PQ default account | V vouch (model) | ERC-2612 permit (bytes sig) | PQ sig via ERC-1271 | rejected | n/a |
| 4 PQ default account | V vouch (model) | ERC-2612 permit (bytes sig) | PQ vouch + dummy sig | accepted | 80373 |
