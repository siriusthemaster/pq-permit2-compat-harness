| phase | auth method | verifier style | permit type | result | gas |
|---|---|---|---|---|---|
| before | ECDSA stealth key | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | accepted | 152028 |
| before | ECDSA stealth key | L legacy ECRECOVER | ERC-2612 permit | accepted | 143704 |
| before | ECDSA stealth key | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | accepted | 144313 |
| before | ECDSA stealth key | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | accepted | 154670 |
| before | ECDSA stealth key | M mixed ECRECOVER/1271 | ERC-2612 permit | accepted | 146344 |
| before | ECDSA stealth key | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | accepted | 146956 |
| before | ECDSA stealth key | V vouch (model) | Permit2 SignatureTransfer + witness | accepted | 157632 |
| before | ECDSA stealth key | V vouch (model) | ERC-2612 permit | accepted | 149314 |
| before | ECDSA stealth key | V vouch (model) | ERC-2612 permit (bytes sig) | accepted | 149929 |
| after | old ECDSA key, signed before migration | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | accepted | 151984 |
| after | old ECDSA key, signed before migration | L legacy ECRECOVER | ERC-2612 permit | accepted | 143667 |
| after | old ECDSA key, signed before migration | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | accepted | 144265 |
| after | old ECDSA key, signed before migration | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | old ECDSA key, signed before migration | M mixed ECRECOVER/1271 | ERC-2612 permit | rejected | n/a |
| after | old ECDSA key, signed before migration | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | old ECDSA key, signed before migration | V vouch (model) | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | old ECDSA key, signed before migration | V vouch (model) | ERC-2612 permit | rejected | n/a |
| after | old ECDSA key, signed before migration | V vouch (model) | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ sig via ERC-1271 | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ sig via ERC-1271 | L legacy ECRECOVER | ERC-2612 permit | rejected | n/a |
| after | PQ sig via ERC-1271 | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ sig via ERC-1271 | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | accepted | 212433 |
| after | PQ sig via ERC-1271 | M mixed ECRECOVER/1271 | ERC-2612 permit | rejected | n/a |
| after | PQ sig via ERC-1271 | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | accepted | 205950 |
| after | PQ sig via ERC-1271 | V vouch (model) | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ sig via ERC-1271 | V vouch (model) | ERC-2612 permit | rejected | n/a |
| after | PQ sig via ERC-1271 | V vouch (model) | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ vouch + dummy sig | L legacy ECRECOVER | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ vouch + dummy sig | L legacy ECRECOVER | ERC-2612 permit | rejected | n/a |
| after | PQ vouch + dummy sig | L legacy ECRECOVER | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ vouch + dummy sig | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer + witness | rejected | n/a |
| after | PQ vouch + dummy sig | M mixed ECRECOVER/1271 | ERC-2612 permit | rejected | n/a |
| after | PQ vouch + dummy sig | M mixed ECRECOVER/1271 | ERC-2612 permit (bytes sig) | rejected | n/a |
| after | PQ vouch + dummy sig | V vouch (model) | Permit2 SignatureTransfer + witness | accepted | 153891 |
| after | PQ vouch + dummy sig | V vouch (model) | ERC-2612 permit | accepted | 145568 |
| after | PQ vouch + dummy sig | V vouch (model) | ERC-2612 permit (bytes sig) | accepted | 146166 |
