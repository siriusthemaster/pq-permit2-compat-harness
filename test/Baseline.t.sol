// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {HarnessBase} from "./utils/HarnessBase.sol";
import {Style} from "../src/verifiers/SigCheck.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Baseline before any PQ migration: fixture x verifier style x permit type x auth
///         method. Asserts every cell against the expected outcome and writes the table to
///         docs/baseline-table.md (gas measured in the local Foundry EVM).
contract BaselineTest is HarnessBase {
    function test_baselineMatrix() public {
        string memory table = string.concat(
            "| fixture | verifier style | permit type | auth method | result | gas |\n", "|---|---|---|---|---|---|\n"
        );
        string memory json;
        uint256 accepted;
        for (uint256 fi; fi < 3; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 3; ++k) {
                    for (uint256 m; m < 2; ++m) {
                        uint256 snap = vm.snapshotState();
                        (bool ok, uint256 gasUsed) = _run(Style(st), Fix(fi), Kind(k), Method(m), Mut.None);
                        vm.revertToState(snap);
                        bool want = _expected(Style(st), Fix(fi), Method(m));
                        assertEq(ok, want, _cellName(Style(st), Fix(fi), Kind(k), Method(m)));
                        if (ok) ++accepted;
                        json = _jappend(
                            json,
                            _jrow(
                                fixtures[fi].label,
                                _styleName(Style(st)),
                                _kindName(Kind(k)),
                                _methodName(Method(m)),
                                ok,
                                gasUsed
                            )
                        );
                        table = string.concat(
                            table,
                            "| ",
                            fixtures[fi].label,
                            " | ",
                            _styleName(Style(st)),
                            " | ",
                            _kindName(Kind(k)),
                            " | ",
                            _methodName(Method(m)),
                            " | ",
                            ok ? "accepted" : "rejected",
                            " | ",
                            ok ? vm.toString(gasUsed) : "n/a",
                            " |\n"
                        );
                    }
                }
            }
        }
        assertEq(accepted, 27, "accepted cell count");
        vm.writeFile("docs/baseline-table.md", table);
        _jwrite("docs/matrix/baseline.json", json);
    }

    /// @dev Positive cells also check the on-chain effect, not just a non-reverting call.
    function test_positiveEffects() public {
        for (uint256 fi; fi < 3; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 m; m < 2; ++m) {
                    if (!_expected(Style(st), Fix(fi), Method(m))) continue;
                    Env storage e = envs[st];
                    address owner = fixtures[fi].account;

                    uint256 snap = vm.snapshotState();
                    (bool ok,) = _run(Style(st), Fix(fi), Kind.Erc2612, Method(m), Mut.None);
                    assertTrue(ok);
                    assertEq(e.token.allowance(owner, spender), AMOUNT, "2612 allowance");
                    assertEq(e.token.nonces(owner), 1, "2612 nonce");
                    vm.revertToState(snap);

                    snap = vm.snapshotState();
                    (ok,) = _run(Style(st), Fix(fi), Kind.Permit2Single, Method(m), Mut.None);
                    assertTrue(ok);
                    (uint160 amt,, uint48 nonce) = e.permit2.allowance(owner, address(e.token), spender);
                    assertEq(amt, AMOUNT, "permit2 allowance");
                    assertEq(nonce, 1, "permit2 nonce");
                    vm.prank(spender);
                    e.permit2.transferFrom(owner, spender, uint160(AMOUNT), address(e.token));
                    assertEq(e.token.balanceOf(spender), AMOUNT, "permit2 pull");
                    vm.revertToState(snap);

                    snap = vm.snapshotState();
                    (ok,) = _run(Style(st), Fix(fi), Kind.Permit2Transfer, Method(m), Mut.None);
                    assertTrue(ok);
                    assertEq(e.token.balanceOf(spender), AMOUNT, "signature transfer");
                    assertEq(e.token.balanceOf(owner), START_BALANCE - AMOUNT, "owner debited");
                    vm.revertToState(snap);
                }
            }
        }
    }

    function _cellName(Style st, Fix fi, Kind k, Method m) internal view returns (string memory) {
        return
            string.concat(
                fixtures[uint256(fi)].label, " / ", _styleName(st), " / ", _kindName(k), " / ", _methodName(m)
            );
    }
}
