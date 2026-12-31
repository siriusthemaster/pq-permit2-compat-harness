# pq-permit2-compat-harness

Author: Sirius (@siriusthemaster)

Local Foundry harness that checks how permit style approvals (Permit2 PermitSingle, Permit2
SignatureTransfer, ERC-2612 permit) behave for different account types under three signature
verifier styles, before and after a migration of the account fixtures to a post quantum
default account, and for a relayed stealth withdrawal.

Context: contracts in the wild either always use ECRECOVER (style L) or use ECRECOVER when the
wallet has no code and ERC-1271 otherwise (style M). A proposed fix lets a smart contract vouch
for a hash so that ECRECOVER accepts a dummy signature for it (style V). Style V here is a
**local model of that proposal**: `src/verifiers/VouchRegistry.sol` and `ModelEcrecover` in
`src/verifiers/SigCheck.sol`. It is not a precompile and it is not deployed on any chain.

## Layout

| path | content |
|---|---|
| `src/verifiers/` | `SigCheck` (styles L, M, V), `ModelEcrecover` and `VouchRegistry` (local model, with the ECDSA retirement rule), `RealPqAdapter` (real PQ verifier runtimes), `MockPqVerifier` (keyed test oracle) |
| `src/mocks/` | `MockPermit2` (Permit2 type hashes, nonces, domain, witness transfer, nonce invalidation) and `MockERC20Permit` (ERC-2612, plus the `bytes` signature overload) |
| `src/fixtures/` | `Delegate7702` (fixture 2), `SmartWallet1271` (fixture 3), `PqDefaultAccount` (fixture 4 and the migration target of fixtures 1 to 3) |
| `src/relayer/` | `StealthWithdrawRelayer` (relayed stealth withdrawal via Permit2 witness or ERC-2612) |
| `test/` | baseline matrix, negatives, fixture sanity, after migration matrix, stealth withdrawal matrix, real PQ verifier checks |
| `test/vectors/` | real verifier runtimes and one signature vector copied from the local pq-multisig-default-account clone, with their license texts (see `test/vectors/README.md`) |
| `docs/matrix.md` | results |
| `lib/forge-std` | vendored forge-std v1.17.0 sources (MIT or Apache-2.0), so the build needs no network |

## Run

```
forge test
```

All keys are disposable Foundry test keys from `makeAddrAndKey`. Nothing here talks to an RPC.
These are test mocks, not production contracts, and they have not been reviewed for production use.
