| fixture | verifier style | permit type | auth method | result | gas |
|---|---|---|---|---|---|
| 1 plain EOA | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | accepted | 57682 |
| 1 plain EOA | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | accepted | 91120 |
| 1 plain EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | accepted | 78190 |
| 1 plain EOA | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 60324 |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 93785 |
| 1 plain EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 80837 |
| 1 plain EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | Permit2 PermitSingle | ECDSA key | accepted | 63323 |
| 1 plain EOA | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | accepted | 96772 |
| 1 plain EOA | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 1 plain EOA | V vouch (model) | ERC-2612 permit | ECDSA key | accepted | 83815 |
| 1 plain EOA | V vouch (model) | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | accepted | 57759 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | accepted | 91219 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | accepted | 78252 |
| 2 EIP-7702 EOA | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 64927 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 98374 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 85348 |
| 2 EIP-7702 EOA | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 PermitSingle | ECDSA key | accepted | 63444 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | accepted | 59766 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | accepted | 96889 |
| 2 EIP-7702 EOA | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | accepted | 93217 |
| 2 EIP-7702 EOA | V vouch (model) | ERC-2612 permit | ECDSA key | accepted | 83896 |
| 2 EIP-7702 EOA | V vouch (model) | ERC-2612 permit | vouch + dummy sig | accepted | 80216 |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 PermitSingle | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 SignatureTransfer | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | ERC-2612 permit | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | L legacy ECRECOVER | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 PermitSingle | ECDSA key | accepted | 62500 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 PermitSingle | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | ECDSA key | accepted | 95941 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | Permit2 SignatureTransfer | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | ERC-2612 permit | ECDSA key | accepted | 82869 |
| 3 ERC-1271 wallet | M mixed ECRECOVER/1271 | ERC-2612 permit | vouch + dummy sig | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 PermitSingle | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 PermitSingle | vouch + dummy sig | accepted | 59940 |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 SignatureTransfer | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | Permit2 SignatureTransfer | vouch + dummy sig | accepted | 93383 |
| 3 ERC-1271 wallet | V vouch (model) | ERC-2612 permit | ECDSA key | rejected | n/a |
| 3 ERC-1271 wallet | V vouch (model) | ERC-2612 permit | vouch + dummy sig | accepted | 80330 |
