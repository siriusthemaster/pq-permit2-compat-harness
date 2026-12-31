| phase | auth method | verifier style | permit type | result | gas |
|---|---|---|---|---|---|
| before | ECDSA stealth key | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | accepted | 127335 |
| before | ECDSA stealth key | L legacy ECRECOVER | ERC-2612 permit | accepted | 119387 |
| before | ECDSA stealth key | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | accepted | 119712 |
| before | ECDSA stealth key | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | accepted | 129964 |
| before | ECDSA stealth key | M mixed ECRECOVER/1271 | ERC-2612 permit | accepted | 122016 |
| before | ECDSA stealth key | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | accepted | 122341 |
| before | ECDSA stealth key | V vouch (model) | Permit2 SignatureTransfer + witness | accepted | 132922 |
| before | ECDSA stealth key | V vouch (model) | ERC-2612 permit | accepted | 124974 |
| before | ECDSA stealth key | V vouch (model) | ERC-2612 permit (bytes sig) | accepted | 125299 |
| after | old ECDSA key, signed before migration | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | accepted | 127335 |
| after | old ECDSA key, signed before migration | L legacy ECRECOVER | ERC-2612 permit | accepted | 119387 |
| after | old ECDSA key, signed before migration | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | accepted | 119712 |
| after | old ECDSA key, signed before migration | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | old ECDSA key, signed before migration | M mixed ECRECOVER/1271 | ERC-2612 permit | rejected | n/a |
| after | old ECDSA key, signed before migration | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | old ECDSA key, signed before migration | V vouch (model) | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | old ECDSA key, signed before migration | V vouch (model) | ERC-2612 permit | rejected | n/a |
| after | old ECDSA key, signed before migration | V vouch (model) | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ sig via ERC-1271 | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ sig via ERC-1271 | L legacy ECRECOVER | ERC-2612 permit | rejected | n/a |
| after | PQ sig via ERC-1271 | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ sig via ERC-1271 | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | accepted | 155921 |
| after | PQ sig via ERC-1271 | M mixed ECRECOVER/1271 | ERC-2612 permit | rejected | n/a |
| after | PQ sig via ERC-1271 | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | accepted | 148193 |
| after | PQ sig via ERC-1271 | V vouch (model) | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ sig via ERC-1271 | V vouch (model) | ERC-2612 permit | rejected | n/a |
| after | PQ sig via ERC-1271 | V vouch (model) | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ vouch + dummy sig | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ vouch + dummy sig | L legacy ECRECOVER | ERC-2612 permit | rejected | n/a |
| after | PQ vouch + dummy sig | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ vouch + dummy sig | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ vouch + dummy sig | M mixed ECRECOVER/1271 | ERC-2612 permit | rejected | n/a |
| after | PQ vouch + dummy sig | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ vouch + dummy sig | V vouch (model) | Permit2 SignatureTransfer + witness | accepted | 129782 |
| after | PQ vouch + dummy sig | V vouch (model) | ERC-2612 permit | accepted | 121828 |
| after | PQ vouch + dummy sig | V vouch (model) | ERC-2612 permit (bytes sig) | accepted | 122153 |
