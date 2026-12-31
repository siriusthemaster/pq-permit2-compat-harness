# Permit compatibility matrix

Author: Sirius (@siriusthemaster)

## Baseline: before any PQ migration (D-412)

Source: `forge test --match-test test_baselineMatrix` (test/Baseline.t.sol). The test asserts every
cell against the expected outcome and writes the same table to `docs/baseline-table.md`, so the
table below is a copy of measured output, not hand edited. Rerunning gives byte identical output.

Gas label: **local Foundry EVM, measured** (forge 1.10.1, solc 0.8.28, optimizer 200 runs,
evm_version prague). It is the gas of the single external call to `permit` or
`permitTransferFrom`, read with `gasleft()` inside one Foundry test transaction. Accounts are
already warm, there is no 21000 base cost and no calldata cost, so compare numbers with each
other, not with mainnet receipts. For the vouch rows the separate vouch transaction is not
included. Rejected rows show `n/a`.

### Styles

| style | rule | status |
|---|---|---|
| L | ECRECOVER always (older contracts) | mock of existing behaviour |
| M | ECRECOVER if the signer has no code, else ERC-1271 `isValidSignature` (real Permit2 SignatureVerification works like this) | mock of existing behaviour |
| V | same code path as L, but ECRECOVER is the LOCAL MODEL of the proposed vouching ECRECOVER: an account with code vouches for a hash in `VouchRegistry`, then a fixed shape dummy signature (v = 0, s = 0, r = signer address) recovers to that signer for exactly that hash | local model of a proposal, not deployed on any chain |

### Fixtures

| fixture | what it is | key it holds |
|---|---|---|
| 1 plain EOA | address with no code | disposable ECDSA test key |
| 2 EIP-7702 EOA | EOA with a real 7702 delegation designator (`0xef0100` plus `Delegate7702`), set by `vm.signAndAttachDelegation` | the EOA key; the delegate's `isValidSignature` checks that same key, and the delegate can vouch |
| 3 ERC-1271 wallet | `SmartWallet1271` contract | none of its own; an owner ECDSA key signs for it via `isValidSignature`, and the owner can make it vouch |

### Summary (accepted per fixture and style, all three permit types behave the same)

| fixture | L legacy | M mixed | V vouch model |
|---|---|---|---|
| 1 plain EOA | ECDSA accepted | ECDSA accepted | ECDSA accepted; cannot vouch (no code) |
| 2 EIP-7702 EOA | ECDSA accepted | ECDSA accepted via the delegate's ERC-1271 | ECDSA accepted; vouch plus dummy accepted |
| 3 ERC-1271 wallet | rejected (ECRECOVER returns the owner, not the wallet) | owner signature accepted via ERC-1271 | owner ECDSA rejected; vouch plus dummy accepted |

27 of 54 cells are accepted. The dummy signature is rejected by every style when no vouch exists
(`test_dummyWithoutVouchRejectedEverywhere`).

### Negatives (test/Negatives.t.sol)

For each of the 27 accepted cells the harness reruns the cell with one mutation and asserts that
it is rejected:

| mutation | how | result |
|---|---|---|
| wrong signer | ECDSA by an attacker key; for vouch, an attacker wallet vouches the hash while the dummy still names the victim | 27 of 27 rejected |
| replayed nonce | submit the same accepted permit a second time | 27 of 27 rejected |
| expired deadline | warp past the signed deadline | 27 of 27 rejected |
| wrong chain id | digest signed or vouched for chain id plus 1 | 27 of 27 rejected |
| chain id change after signing | `vm.chainId` changes between signing and submit | 27 of 27 rejected |
| tampered amount | submit amount plus 1 against a signature for amount | 27 of 27 rejected |

### Full table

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

## After PQ migration

Not measured yet. Planned in D-413 (PQ default account fixture, migration of fixtures 1 to 3,
relayed stealth withdrawal path).
