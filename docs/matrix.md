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

Rerun in D-413: the D-413 changes to the mocks (ERC-2612 `bytes` overload, Permit2 witness
transfer and nonce invalidation, migration rule in the V model) move the baseline gas by a few
dozen gas per row. The table below is the D-413 rerun; every accept or reject result is
unchanged from D-412 (same 27 of 54, same assertions).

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

## After PQ migration (D-413)

Sources: `forge test --match-test test_afterMigrationMatrix` (test/AfterMigration.t.sol, writes
`docs/after-migration-table.md`) and `forge test --match-test test_stealthWithdrawMatrix`
(test/StealthWithdraw.t.sol, writes `docs/stealth-withdraw-table.md`). Every cell is asserted
against the expected outcome; the tables below are copies of the generated files.

### PQ default account and migration model

| item | what it is |
|---|---|
| `PqDefaultAccount` | account model with no ECDSA key. It authenticates with leanSPHINCS by default and can switch to SLH-DSA-SHA2-128s or ML-DSA-44 (`setAuthenticator`, signed by the current key, replay protected by `configNonce`). Every message it checks is bound to a purpose domain, the chain id and `address(this)`. It answers ERC-1271 `isValidSignature` with a PQ signature and can vouch for exactly one hash in the V model when a PQ signature authorises that vouch |
| fixture 4 | a native `PqDefaultAccount` that never had a key |
| migration of fixtures 1 to 3 | the harness etches the `PqDefaultAccount` runtime onto the fixture address and initialises it with a leanSPHINCS key in the same step. Address, balances, token allowances and Permit2 nonces stay. This models a protocol level conversion to a default account; it is not EIP-8141 code |
| migration rule (V only) | at initialisation the account retires its ECDSA path in the local ECRECOVER model, so V no longer returns the address for a real ECDSA signature. L uses today's ECRECOVER and has no such rule. V shares L's code path, so this row also shows what L would do if the rule lived in the ECRECOVER precompile itself |
| PQ signatures in the permit flows | `MockPqVerifier`, a keyed test oracle with the real key and signature sizes (40/6772, 32/7856, 1312/2420 bytes). Permit digests only exist at test time and this harness has no PQ signer, so the real verifiers cannot sign them. Gas in rows that run a PQ check is therefore **mock verifier gas**, not leanSPHINCS gas |
| real verifiers | `RealPqAdapter` with the real leanSPHINCS, SLH-DSA-SHA2-128s and ML-DSA-44 (standalone) runtimes and one real signature vector, copied from the local reference clone pq-multisig-default-account (test/RealPqVerifier.t.sol) |

### Real verifier gas (local Foundry EVM, measured)

Gas of one external `RealPqAdapter.verify` call on the real runtimes for the vector message
(`forge test --match-test test_realVerifiersAcceptVectorAndMeasureGas`, writes
`docs/pq-verify-gas.md`). Same caveats as above: warm accounts, no base or calldata cost.

| algorithm | pk bytes | sig bytes | verify gas |
|---|---|---|---|
| leanSPHINCS | 40 | 6772 | 563431 |
| SLH-DSA-SHA2-128s | 32 | 7856 | 1018860 |
| ML-DSA-44 | 1312 | 2420 | 3346451 |

### Summary (accepted per fixture and style after migration)

| auth method | L legacy | M mixed | V vouch model |
|---|---|---|---|
| old ECDSA key, signed before migration (fixtures 1 to 3) | accepted for fixtures 1 and 2 while the permit nonce is open and the deadline not passed; fixture 3 rejected as before | rejected (the address has code, ERC-1271 of the PQ account knows no ECDSA) | rejected (migration rule) |
| PQ signature via ERC-1271 (fixtures 1 to 4) | rejected (L only runs ECRECOVER) | accepted for Permit2 PermitSingle, Permit2 SignatureTransfer and ERC-2612 with a `bytes` signature; rejected for ERC-2612 `v,r,s`, which cannot carry a PQ signature | rejected |
| PQ authorised vouch plus dummy signature (fixtures 1 to 4) | rejected | rejected (ERC-1271 does not accept the dummy) | accepted for all four permit types |

36 of 132 cells are accepted. Fixture 4 has no old ECDSA rows (it never had a key).

Old ECDSA permits after migration (test/AfterMigration.t.sol):

| case | result |
|---|---|
| M and V, fixtures 1 and 2, all four permit types: the same signature is accepted before migration and rejected after it | `test_oldEcdsaRejectedByMigrationRule` passes |
| L, Permit2 PermitSingle and SignatureTransfer: accepted after migration while the nonce is open, rejected once the migrated account calls `invalidateNonces` or `invalidateUnorderedNonces` | `test_oldEcdsaRejectedOnceNonceInvalidated_Legacy` passes |
| L, ERC-2612: no nonce invalidation exists and an L token cannot check a PQ signature, so the old permit stays valid until its deadline, then is rejected | `test_oldEcdsa2612_Legacy_endsOnlyAtDeadline` passes |
| a permit used before migration, replayed after it, all styles and types | rejected (`test_oldEcdsaConsumedBeforeMigrationStaysRejected`) |

Vouch and binding checks:

| case | result |
|---|---|
| a vouch for hash X (amount) does not validate hash Y (amount plus 1), fixtures 1 to 4, four permit types | rejected; X itself accepted (`test_vouchForXDoesNotValidateY`) |
| a vouch by account A for B's digest, dummy naming B or naming A | rejected (`test_vouchByADoesNotValidateB`) |
| two accounts with the same PQ key: A's ERC-1271 signature or vouch authorisation used for B | rejected (`test_samePqKeyNoCrossAccountReplay`) |
| dummy signature without a vouch, fixtures 1 to 4, all styles, four permit types | 48 of 48 rejected (`test_dummyRejectedWithoutVouch`) |
| switch leanSPHINCS to SLH-DSA to ML-DSA: old key's signatures stop working, the switch cannot be replayed, the new key's permits are accepted in M | `test_setAuthenticatorToSlhDsaThenMlDsa` passes |
| PQ permit with tampered amount, changed chain id, wrong PQ key, replay | rejected (`test_pqPermitNegatives`) |

### Full table after migration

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

## Relayed stealth withdrawal (D-413)

A stealth account (a disposable plain EOA before migration, a `PqDefaultAccount` at the same
address after it) holds tokens and no gas. A relayer operator submits its permit to
`StealthWithdrawRelayer`, which pulls amount plus fee, pays the recipient and pays the fee to
the operator. Accepted rows also check balances: recipient plus amount, operator plus fee,
stealth account minus both. Rejected rows check that no funds moved.

| path | what the signature binds |
|---|---|
| Permit2 SignatureTransfer with witness (`permitWitnessTransferFrom`) | token, amount plus fee, spender (relayer contract), nonce, deadline and the witness: recipient, amount, fee and fee receiver. Changing any of them is rejected (`test_permit2WitnessBindsWithdrawalTerms`) |
| ERC-2612 permit (`v,r,s` or `bytes`) | owner, spender (relayer contract), value, nonce, deadline. Recipient and fee split are not signed, so this path trusts the submitter (`test_erc2612PathDoesNotBindRecipient` shows the same signature paying a different recipient) |

17 of 36 rows are accepted: all 9 before migration; after migration the old ECDSA withdrawal
in L only (3), the PQ ERC-1271 withdrawal in M through Permit2 witness and ERC-2612 `bytes` (2),
and the vouch withdrawal in V (3). The old ECDSA withdrawal in L is rejected once the migrated
stealth account burns the Permit2 nonce (`test_stealthOldEcdsaRejectedOnceNonceInvalidated_Legacy`).
Gas is the relayer call; the M PQ rows use the mock PQ verifier.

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
