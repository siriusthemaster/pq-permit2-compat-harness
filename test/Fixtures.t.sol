// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {HarnessBase} from "./utils/HarnessBase.sol";
import {Style, ModelEcrecover} from "../src/verifiers/SigCheck.sol";
import {VouchRegistry} from "../src/verifiers/VouchRegistry.sol";
import {MockPermit2} from "../src/mocks/MockPermit2.sol";

/// @author Sirius (@siriusthemaster)
/// @notice Sanity checks on the fixtures, the type hashes and the vouch model itself.
contract FixturesTest is HarnessBase {
    function test_fixtureCodeShapes() public view {
        assertEq(fixtures[0].account.code.length, 0, "plain EOA has no code");
        bytes memory code = fixtures[1].account.code;
        assertEq(code.length, 23, "7702 designator length");
        assertEq(bytes3(code), bytes3(0xef0100), "7702 designator prefix");
        address target;
        assembly {
            target := shr(96, mload(add(code, 0x23)))
        }
        assertEq(target, address(delegateImpl), "7702 delegation target");
        assertGt(fixtures[2].account.code.length, 23, "1271 wallet is a full contract");
    }

    function test_typehashesMatchPermit2Strings() public view {
        MockPermit2 p2 = envs[0].permit2;
        assertEq(p2.PERMIT_DETAILS_TYPEHASH(), T_DETAILS);
        assertEq(p2.PERMIT_SINGLE_TYPEHASH(), T_SINGLE);
        assertEq(p2.TOKEN_PERMISSIONS_TYPEHASH(), T_TOKEN_PERMS);
        assertEq(p2.PERMIT_TRANSFER_FROM_TYPEHASH(), T_TRANSFER);
        assertEq(envs[0].token.PERMIT_TYPEHASH(), T_PERMIT_2612);
    }

    function test_dummySignatureShape() public pure {
        address a = address(0xBEEF);
        bytes memory d = ModelEcrecover.dummySignature(a);
        assertEq(d.length, 65);
        assertEq(uint8(d[64]), 0, "v is 0, never valid for the real precompile");
        assertEq(ecrecover(bytes32(uint256(1)), 0, bytes32(uint256(uint160(a))), bytes32(0)), address(0));
    }

    function test_plainEoaCannotVouch() public {
        vm.prank(fixtures[0].account);
        vm.expectRevert(abi.encodeWithSelector(VouchRegistry.VouchRequiresCode.selector, fixtures[0].account));
        registry.vouch(keccak256("x"));
    }

    function test_dummyWithoutVouchRejectedEverywhere() public {
        for (uint256 fi; fi < 3; ++fi) {
            for (uint256 st; st < 3; ++st) {
                for (uint256 k; k < 3; ++k) {
                    Env storage e = envs[st];
                    address owner = fixtures[fi].account;
                    uint256 deadline = block.timestamp + 1 hours;
                    (bool ok,) = _submit(Kind(k), e, owner, AMOUNT, deadline, ModelEcrecover.dummySignature(owner));
                    assertFalse(ok, "dummy accepted without vouch");
                }
            }
        }
    }

    function test_vouchForOtherHashDoesNotValidate() public {
        Env storage e = envs[uint256(Style.Vouch)];
        address owner = fixtures[2].account;
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 digest = _digest(Kind.Erc2612, e, owner, AMOUNT, deadline, block.chainid);
        _vouch(Fix.Wallet1271, keccak256(abi.encode(digest, "other")));
        (bool ok,) = _submit(Kind.Erc2612, e, owner, AMOUNT, deadline, ModelEcrecover.dummySignature(owner));
        assertFalse(ok);
        _vouch(Fix.Wallet1271, digest);
        (ok,) = _submit(Kind.Erc2612, e, owner, AMOUNT, deadline, ModelEcrecover.dummySignature(owner));
        assertTrue(ok);
    }

    function test_dummyWithDirtyHighBitsRejected() public {
        Env storage e = envs[uint256(Style.Vouch)];
        address owner = fixtures[2].account;
        uint256 deadline = block.timestamp + 1 hours;
        bytes32 digest = _digest(Kind.Erc2612, e, owner, AMOUNT, deadline, block.chainid);
        _vouch(Fix.Wallet1271, digest);
        bytes memory dirty =
            abi.encodePacked(bytes32(uint256(uint160(owner)) | (uint256(1) << 200)), bytes32(0), uint8(0));
        (bool ok,) = _submit(Kind.Erc2612, e, owner, AMOUNT, deadline, dirty);
        assertFalse(ok);
    }
}
