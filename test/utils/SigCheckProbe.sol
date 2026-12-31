// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Style, SigCheck} from "../../src/verifiers/SigCheck.sol";
import {VouchRegistry} from "../../src/verifiers/VouchRegistry.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Exposes the SigCheck library used by the mocks, so fuzz and symbolic tests can call
///         the exact code path the mock Permit2 and the mock ERC-2612 token run.
contract SigCheckProbe {
    function isValid(Style style, VouchRegistry registry, address signer, bytes32 hash, bytes calldata sig)
        external
        view
        returns (bool)
    {
        return SigCheck.isValid(style, registry, signer, hash, sig);
    }
}
