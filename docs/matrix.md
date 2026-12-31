# Permit compatibility matrix

Author: Sirius (@siriusthemaster)

## Baseline: before any PQ migration (D-412)

Source: `forge test --match-test test_baselineMatrix` (test/Baseline.t.sol). The test asserts every
cell against the expected outcome and writes the same table to `docs/baseline-table.md`, so the
table below is a copy of measured output, not hand edited. Rerunning gives byte identical output.

Gas label: **local Foundry EVM, measured** (forge 1.10.1, solc 0.8.28, optimizer 200 runs,
evm_version prague). Since D-414 it is the execution gas of the single inner call to `permit` or
`permitTransferFrom`, read with `gasleft()` inside `test/utils/GasMeter.sol`, which makes the call
from its own fresh call frame. Accounts are warm, there is no 21000 base cost and no calldata
cost, so compare numbers with each other, not with mainnet receipts. For the vouch rows the
separate vouch call is not included. Rejected rows show `n/a`.

Correction in D-414: D-412 and D-413 read `gasleft()` in the test function itself and described
that as "no 21000 base cost and no calldata cost". That description was wrong. A probe in
forge 1.10.1 showed that a call made directly from the test function is charged like a separate
transaction (an empty call: 22258 gas in the test frame, 3288 gas as an inner call; each extra
zero calldata byte added 10 gas in the test frame), and that the reading also grew with the memory
the test had allocated (the same 7000 byte call: 94173 gas, then 99979 gas after a 200000 byte
allocation in the test). All gas in this file and in `docs/matrix.json` is now the inner call
number. Every accept or reject result is unchanged (same 27 of 54, same assertions).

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

<!-- generated:baseline -->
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
<!-- /generated:baseline -->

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

Gas of one inner `RealPqAdapter.verify` call through `GasMeter` on the real runtimes for the
vector message (`forge test --match-test test_realVerifiersAcceptVectorAndMeasureGas`, writes
`docs/pq-verify-gas.md`). Same caveats as above: warm accounts, no base or calldata cost. The
adapter adds a dispatch and a calldata copy on top of the bare verifier. For comparison, the
reference clone pq-multisig-default-account (README, "measured here") lists bare `verify` calls
of 82,212 (leanSPHINCS), 465,513 (SLH-DSA-SHA2-128s) and 3,079,394 (ML-DSA-44 standalone). The
D-413 numbers in this section (563431, 1018860, 3346451) were test frame readings and are
superseded.

<!-- generated:pq_verify_gas -->
| algorithm | pk bytes | sig bytes | verify gas |
|---|---|---|---|
| leanSPHINCS | 40 | 6772 | 91196 |
| SLH-DSA-SHA2-128s | 32 | 7856 | 475301 |
| ML-DSA-44 | 1312 | 2420 | 3086246 |
<!-- /generated:pq_verify_gas -->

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

<!-- generated:after_migration -->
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
<!-- /generated:after_migration -->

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
Gas is the inner relayer call through `GasMeter`; the M PQ rows use the mock PQ verifier.

<!-- generated:stealth_withdraw -->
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
<!-- /generated:stealth_withdraw -->

## Fuzz, symbolic checks and machine readable matrix (D-414)

### Property

No combination of permit fields and vouch state makes a permit valid for a signer unless, for the
exact digest the verifier checks, (a) the real ECRECOVER returns the signer, or (b) the signer has
code and its ERC-1271 `isValidSignature` returns the magic value, or (c) the signer vouched for
exactly that digest in the local `VouchRegistry` model.

| check | what is fuzzed or symbolic | result |
|---|---|---|
| `testFuzz_sigCheckNeedsEcdsaOr1271OrVouch` (test/Fuzz.t.sol) | style; signer (fixtures 1 to 3 each migrated or not, native PQ account, attacker wallet, free ECDSA key, arbitrary address); digest; up to three vouches by any actor for the exact digest, a one bit near miss or an unrelated hash; signature (raw bytes, ECDSA by any pool key, high-s ECDSA twin, dummy naming any actor, dummy with v, s or high r bits corrupted or one byte short, PQ ERC-1271 signature) | 2000 runs, pass. Asserts the property and the exact per style rule |
| `testFuzz_permitNeedsEcdsaOr1271OrVouch` (test/Fuzz.t.sol) | style; permit type (Permit2 PermitSingle, Permit2 SignatureTransfer, ERC-2612, ERC-2612 `bytes`); owner and migration state; spender, amount, deadline, nonce, expiration; one field (amount, spender, deadline, nonce, chain id) changed between the signed and the submitted permit; expiry; authorisation (ECDSA, PQ ERC-1271, vouch plus dummy naming owner or actor, raw bytes) by the owner or any other actor; one extra vouch for the signed digest, the submitted digest or an unrelated hash | 2000 runs, pass. Asserts the property and that the outcome equals the oracle on the submitted digest |
| `test_fuzzBodiesReachAccept` (test/Fuzz.t.sol) | the permit fuzz body with fixed legitimate inputs, four permit types | ECDSA (L), vouch (V) and PQ ERC-1271 (M, not ERC-2612 `v,r,s`) accepted, so the fuzz body is not vacuous |
| `check_legacyNeedsEcdsa` (test/symbolic/SigCheckSymbolic.t.sol, Halmos) | symbolic digest, signer, v, r, s and one vouched hash | pass: L accepts only when ECRECOVER returns the signer |
| `check_vouchNeedsEcdsaOrExactVouch` (Halmos) | same | pass: V accepts only for ECRECOVER returning the signer, or for the vouching account and exactly the vouched hash |

Fuzz seed is fixed in `foundry.toml` (`seed = "0xd414"`, `runs = 2000`), so reruns are
reproducible. Halmos treats ECRECOVER as an uninterpreted function, so the two symbolic checks hold
for any ECRECOVER behaviour; style M calls an arbitrary contract and is covered by the fuzz only.

Sensitivity, measured once in D-414 by editing `src/verifiers/SigCheck.sol` locally and reverting
the edit afterwards:

| mutant | caught by |
|---|---|
| V also accepts the dummy when the signer vouched for the digest with its last bit flipped | `testFuzz_sigCheckNeedsEcdsaOr1271OrVouch` and Halmos `check_vouchNeedsEcdsaOrExactVouch` (the permit level fuzz did not catch this one: its near miss digests come from changed fields, not from a one bit flip) |
| L and V accept any non zero ECRECOVER result instead of only the signer | both fuzz tests |

In one instrumented local run of 2000 cases each, 87 permit fuzz cases and 71 SigCheck fuzz cases
were accepted, the rest rejected. Both directions of the rule are exercised.

### docs/matrix.json

The four matrix tests write their rows to `docs/matrix/*.json` in the same loop that writes the
markdown tables. `python3 -I scripts/matrix.py build` merges them into `docs/matrix.json` (rows as
objects, accepted and total counts, the gas label). `python3 -I scripts/matrix.py check` fails if
`docs/matrix.json` differs from the fragments, if any generated `docs/*-table.md` or any marked
table in this file or in `README.md` differs from `docs/matrix.json`, if an accepted count
(27 of 54, 36 of 132, 17 of 36) is missing, or if an em or en dash appears.
