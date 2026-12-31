// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Vm} from "forge-std/Vm.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Gas probe (D-414). Makes the measured call as an inner call from its own fresh call
///         frame and reads gasleft() around it there. In forge 1.10.1 a call made directly from
///         the test function is charged like a separate transaction (base cost plus calldata
///         cost) and the reading also grows with the memory the test has allocated, so
///         measuring in the test frame mixes harness overhead into the number. Measured here:
///         the execution gas of one inner CALL (warm target, no base cost, no calldata cost).
contract GasMeter {
    Vm internal constant vm = Vm(address(uint160(uint256(keccak256("hevm cheat code")))));

    /// @param sender if non zero, the measured call runs with msg.sender = sender (vm.prank).
    function measure(address target, bytes calldata data, address sender) external returns (bool ok, uint256 gasUsed) {
        bytes memory d = data;
        if (sender != address(0)) vm.prank(sender);
        uint256 g = gasleft();
        (ok,) = target.call(d);
        gasUsed = g - gasleft();
    }
}
