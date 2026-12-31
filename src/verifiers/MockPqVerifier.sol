// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IPqVerifier, PqAlg} from "../interfaces/IPqVerifier.sol";

/// @title MockPqVerifier (TEST ORACLE, NOT A PQ SCHEME)
/// @author Sirius (@siriusthemaster)
/// @notice Stand in for the real PQ verifiers so permit digests that only exist at test time
///         can be signed inside Foundry. A key is a 32 byte secret; its public key is a hash of
///         the secret padded to the real public key size of the algorithm. Only a caller that
///         presents the secret can register a signature for (pk, alg, message), and verify
///         accepts exactly the registered bytes. Signature and key sizes match the real
///         verifiers, so calldata shapes and length checks are the real ones; gas is not.
contract MockPqVerifier is IPqVerifier {
    mapping(bytes32 pkHash => mapping(uint8 alg => mapping(bytes32 message => bytes32 sigHash))) internal signed;

    function publicKey(uint8 alg, bytes32 secret) public pure returns (bytes memory pk) {
        pk = new bytes(PqAlg.pkLen(alg));
        bytes32 h = keccak256(abi.encode("mockpq.pk", alg, secret));
        assembly ("memory-safe") {
            mstore(add(pk, 0x20), h)
        }
    }

    function sign(uint8 alg, bytes32 secret, bytes32 message) external returns (bytes memory sig) {
        sig = new bytes(PqAlg.sigLen(alg));
        bytes32 h = keccak256(abi.encode("mockpq.sig", alg, secret, message));
        assembly ("memory-safe") {
            mstore(add(sig, 0x20), h)
        }
        signed[keccak256(publicKey(alg, secret))][alg][message] = keccak256(sig);
    }

    function verify(uint8 alg, bytes calldata pk, bytes32 message, bytes calldata sig) external view returns (bool) {
        if (pk.length != PqAlg.pkLen(alg) || sig.length != PqAlg.sigLen(alg)) return false;
        bytes32 want = signed[keccak256(pk)][alg][message];
        return want != bytes32(0) && want == keccak256(sig);
    }
}
