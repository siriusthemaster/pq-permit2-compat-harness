# Vendored verifier runtimes and vector

Copied read only from the local reference clone pq-multisig-default-account at commit
`112c208a0e9d1334b5401795018351d41efa9cc5`. Origins as recorded in that repo's `vendor/README.md`:

- `bytecode/leansphincs.hex`: leanSPHINCS EVM verifier from ethereum/lean-sphincs (MIT or
  Apache-2.0, see `LICENSE-MIT-lean-sphincs` and `LICENSE-APACHE-lean-sphincs`).
- `bytecode/SLHDSA128s.hex`, `bytecode/MLDSA44Standalone.hex`, `bytecode/MLDSAForward2.hex`,
  `bytecode/MLDSA44Matrix3.hex`: from ethereum/evm-pq-verifiers (MIT, see
  `LICENSE-MIT-evm-pq-verifiers`).
- `pq-vector.json`: the fields `bound`, `lean_pk`, `lean_sig`, `slh_pk`, `slh_sig`, `ml_pk`,
  `ml_sig` of that repo's `docs/lean-vector.json` (signatures made by its Rust SDK with
  disposable keys), with a `0x` prefix added.
