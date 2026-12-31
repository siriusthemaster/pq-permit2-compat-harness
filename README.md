# pq-permit2-compat-harness

Author: Sirius (@siriusthemaster)

Local Foundry harness that checks how permit style approvals (Permit2 PermitSingle, Permit2
SignatureTransfer, ERC-2612 permit) behave for different account types under three signature
verifier styles, as a baseline for a later migration to post quantum default accounts.

Context: contracts in the wild either always use ECRECOVER (style L) or use ECRECOVER when the
wallet has no code and ERC-1271 otherwise (style M). A proposed fix lets a smart contract vouch
for a hash so that ECRECOVER accepts a dummy signature for it (style V). Style V here is a
**local model of that proposal**: `src/verifiers/VouchRegistry.sol` and `ModelEcrecover` in
`src/verifiers/SigCheck.sol`. It is not a precompile and it is not deployed on any chain.

## Layout

| path | content |
|---|---|
| `src/verifiers/` | `SigCheck` (styles L, M, V), `ModelEcrecover` and `VouchRegistry` (local model) |
| `src/mocks/` | `MockPermit2` (Permit2 type hashes, nonces and domain) and `MockERC20Permit` (ERC-2612) |
| `src/fixtures/` | `Delegate7702` (delegation target for fixture 2) and `SmartWallet1271` (fixture 3) |
| `test/` | baseline matrix, negatives and fixture sanity tests |
| `docs/matrix.md` | results |
| `lib/forge-std` | vendored forge-std v1.17.0 sources (MIT or Apache-2.0), so the build needs no network |

## Run

```
forge test
```

All keys are disposable Foundry test keys from `makeAddrAndKey`. Nothing here talks to an RPC.
These are test mocks, not production contracts, and they have not been reviewed for production use.
