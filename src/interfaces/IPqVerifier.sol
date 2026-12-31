// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

/// @notice Post quantum signature verifier used by the PQ default account fixture.
///         alg 0 = leanSPHINCS, 1 = SLH-DSA-SHA2-128s, 2 = ML-DSA-44.
interface IPqVerifier {
    function verify(uint8 alg, bytes calldata pk, bytes32 message, bytes calldata sig) external view returns (bool);
}

/// @notice Shared algorithm ids and the public key and signature sizes of the real verifiers.
library PqAlg {
    uint8 internal constant LEAN = 0;
    uint8 internal constant SLH = 1;
    uint8 internal constant ML = 2;

    function pkLen(uint8 alg) internal pure returns (uint256) {
        return alg == LEAN ? 40 : alg == SLH ? 32 : alg == ML ? 1312 : 0;
    }

    function sigLen(uint8 alg) internal pure returns (uint256) {
        return alg == LEAN ? 6772 : alg == SLH ? 7856 : alg == ML ? 2420 : 0;
    }

    function name(uint8 alg) internal pure returns (string memory) {
        return alg == LEAN ? "leanSPHINCS" : alg == SLH ? "SLH-DSA-SHA2-128s" : alg == ML ? "ML-DSA-44" : "unknown";
    }
}
