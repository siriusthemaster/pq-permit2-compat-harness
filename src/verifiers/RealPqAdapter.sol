// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IPqVerifier, PqAlg} from "../interfaces/IPqVerifier.sol";

interface ILeanSphincs {
    function verify(bytes calldata pk, bytes calldata message, bytes calldata sig) external pure returns (bool);
}

/// @title RealPqAdapter
/// @author Sirius (@siriusthemaster)
/// @notice Dispatches to the real EVM verifier runtimes (leanSPHINCS from ethereum/lean-sphincs,
///         SLH-DSA-SHA2-128s and standalone ML-DSA-44 from ethereum/evm-pq-verifiers). The
///         calling conventions are copied from RealPqVerifier in the local reference clone
///         pq-multisig-default-account (read only):
///         - leanSPHINCS `verify(pk, message || 8 zero bytes, sig)`
///         - SLH-DSA `pk || sig || message`, returns the word 1 or reverts
///         - ML-DSA-44 standalone `pk || sig || message`, returns the word 1 or reverts
///         The runtimes are etched in tests from test/vectors/bytecode. Not deployed anywhere.
contract RealPqAdapter is IPqVerifier {
    address public immutable lean;
    address public immutable slh;
    address public immutable mldsa;

    constructor(address lean_, address slh_, address mldsa_) {
        lean = lean_;
        slh = slh_;
        mldsa = mldsa_;
    }

    function verify(uint8 alg, bytes calldata pk, bytes32 message, bytes calldata sig) external view returns (bool) {
        if (pk.length != PqAlg.pkLen(alg) || sig.length != PqAlg.sigLen(alg)) return false;
        if (alg == PqAlg.LEAN) {
            try ILeanSphincs(lean).verify(pk, abi.encodePacked(message, bytes8(0)), sig) returns (bool ok) {
                return ok;
            } catch {
                return false;
            }
        }
        // pk and sig lengths are fixed per alg (checked above), so the concatenation is unambiguous.
        return _wordOne(alg == PqAlg.SLH ? slh : mldsa, bytes.concat(pk, sig, message));
    }

    function _wordOne(address target, bytes memory input) private view returns (bool) {
        (bool ok, bytes memory out) = target.staticcall(input);
        if (!ok || out.length != 32) return false;
        return abi.decode(out, (uint256)) == 1;
    }
}
