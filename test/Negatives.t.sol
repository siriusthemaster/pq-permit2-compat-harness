// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {HarnessBase} from "./utils/HarnessBase.sol";
import {Style} from "../src/verifiers/SigCheck.sol";

/// @author Sirius (@siriusthemaster)
/// @notice For every cell that the baseline accepts, each mutation must be rejected:
///         wrong signer, replayed nonce, expired deadline, wrong chain id, tampered amount.
contract NegativesTest is HarnessBase {
    function test_rejectsWrongSigner() public {
        _sweep(Mut.WrongSigner);
    }

    function test_rejectsReplayedNonce() public {
        _sweep(Mut.Replay);
    }

    function test_rejectsExpiredDeadline() public {
        _sweep(Mut.Expired);
    }

    function test_rejectsWrongChainId() public {
        _sweep(Mut.WrongChain);
    }

    function test_rejectsTamperedAmount() public {
        _sweep(Mut.TamperedAmount);
    }

    /// @dev Signature is valid at signing time, then the chain id changes under it
    ///      (fork style), which must also invalidate it because domains are recomputed.
    function test_rejectsAfterChainIdChange() public {
        uint256 n;
        for (uint256 fi; fi < 3; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 3; ++k) {
                    for (uint256 m; m < 2; ++m) {
                        if (!_expected(Style(st), Fix(fi), Method(m))) continue;
                        uint256 snap = vm.snapshotState();
                        Env storage e = envs[st];
                        address owner = fixtures[fi].account;
                        uint256 deadline = block.timestamp + 1 hours;
                        bytes32 digest = _digest(Kind(k), e, owner, AMOUNT, deadline, block.chainid);
                        bytes memory sig = _auth(Fix(fi), Method(m), digest, false);
                        vm.chainId(block.chainid + 7);
                        (bool ok,) = _submit(Kind(k), e, owner, AMOUNT, deadline, sig);
                        assertFalse(ok, "accepted after chain id change");
                        vm.revertToState(snap);
                        ++n;
                    }
                }
            }
        }
        assertEq(n, 27);
    }

    function _sweep(Mut mut) internal {
        uint256 n;
        for (uint256 fi; fi < 3; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 3; ++k) {
                    for (uint256 m; m < 2; ++m) {
                        if (!_expected(Style(st), Fix(fi), Method(m))) continue;
                        uint256 snap = vm.snapshotState();
                        (bool ok,) = _run(Style(st), Fix(fi), Kind(k), Method(m), mut);
                        assertFalse(
                            ok,
                            string.concat(
                                "mutation accepted: ",
                                fixtures[fi].label,
                                " / ",
                                _styleName(Style(st)),
                                " / ",
                                _kindName(Kind(k)),
                                " / ",
                                _methodName(Method(m))
                            )
                        );
                        vm.revertToState(snap);
                        ++n;
                    }
                }
            }
        }
        assertEq(n, 27, "every accepted cell was mutated");
    }
}
