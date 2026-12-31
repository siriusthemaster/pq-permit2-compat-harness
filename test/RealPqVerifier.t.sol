// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Test} from "forge-std/Test.sol";
import {PqAlg} from "../src/interfaces/IPqVerifier.sol";
import {RealPqAdapter} from "../src/verifiers/RealPqAdapter.sol";
import {PqDefaultAccount} from "../src/fixtures/PqDefaultAccount.sol";
import {VouchRegistry} from "../src/verifiers/VouchRegistry.sol";
import {GasMeter} from "./utils/GasMeter.sol";

/// @author Sirius (@siriusthemaster)
/// @notice The PQ default account's verifier interface wired to the real EVM verifier runtimes
///         (test/vectors/bytecode) and a real signature vector (test/vectors/pq-vector.json),
///         both copied from the local reference clone pq-multisig-default-account. The vector
///         signs one fixed 32 byte message, so this suite checks the real verify path; the
///         permit flows, whose digests only exist at test time, use MockPqVerifier.
contract RealPqVerifierTest is Test {
    address constant LEAN = address(0x51);
    address constant SLH = address(0x52);
    address constant ML_STANDALONE = address(0x55);
    // Helper runtimes the ML-DSA-44 verifier calls at fixed addresses (as in the reference).
    address constant FORWARD2 = 0x378B1A8Cb95120513d57b6ebe8a6BEa4651b6ef3;
    address constant MATRIX3 = 0xB14402f07A897109776c2b40042De73d8d5635E3;

    RealPqAdapter adapter;
    GasMeter meter;
    bytes32 message;
    bytes[3] pks;
    bytes[3] sigs;

    function setUp() public {
        _etch(LEAN, "test/vectors/bytecode/leansphincs.hex");
        _etch(SLH, "test/vectors/bytecode/SLHDSA128s.hex");
        _etch(ML_STANDALONE, "test/vectors/bytecode/MLDSA44Standalone.hex");
        _etch(FORWARD2, "test/vectors/bytecode/MLDSAForward2.hex");
        _etch(MATRIX3, "test/vectors/bytecode/MLDSA44Matrix3.hex");
        adapter = new RealPqAdapter(LEAN, SLH, ML_STANDALONE);
        meter = new GasMeter();

        string memory json = vm.readFile("test/vectors/pq-vector.json");
        message = vm.parseJsonBytes32(json, ".bound");
        pks[0] = vm.parseJsonBytes(json, ".lean_pk");
        sigs[0] = vm.parseJsonBytes(json, ".lean_sig");
        pks[1] = vm.parseJsonBytes(json, ".slh_pk");
        sigs[1] = vm.parseJsonBytes(json, ".slh_sig");
        pks[2] = vm.parseJsonBytes(json, ".ml_pk");
        sigs[2] = vm.parseJsonBytes(json, ".ml_sig");
    }

    function test_realVerifiersAcceptVectorAndMeasureGas() public {
        string memory table = "| algorithm | pk bytes | sig bytes | verify gas |\n|---|---|---|---|\n";
        string memory json;
        for (uint8 alg; alg < 3; ++alg) {
            assertEq(pks[alg].length, PqAlg.pkLen(alg), "pk length");
            assertEq(sigs[alg].length, PqAlg.sigLen(alg), "sig length");
            (bool called, uint256 used) = meter.measure(
                address(adapter), abi.encodeCall(RealPqAdapter.verify, (alg, pks[alg], message, sigs[alg])), address(0)
            );
            assertTrue(called, PqAlg.name(alg));
            assertTrue(adapter.verify(alg, pks[alg], message, sigs[alg]), PqAlg.name(alg));
            table = string.concat(
                table,
                "| ",
                PqAlg.name(alg),
                " | ",
                vm.toString(pks[alg].length),
                " | ",
                vm.toString(sigs[alg].length),
                " | ",
                vm.toString(used),
                " |\n"
            );
            string memory row = string.concat(
                "[\"",
                PqAlg.name(alg),
                "\",",
                vm.toString(pks[alg].length),
                ",",
                vm.toString(sigs[alg].length),
                ",",
                vm.toString(used),
                "]"
            );
            json = alg == 0 ? string.concat("  ", row) : string.concat(json, ",\n  ", row);
        }
        vm.writeFile("docs/pq-verify-gas.md", table);
        vm.writeFile("docs/matrix/pq-verify-gas.json", string.concat("{\"rows\": [\n", json, "\n]}\n"));
    }

    function test_realVerifiersRejectMutations() public view {
        for (uint8 alg; alg < 3; ++alg) {
            bytes memory bad = bytes.concat(sigs[alg]);
            bad[bad.length / 2] = bytes1(uint8(bad[bad.length / 2]) ^ 0x01);
            assertFalse(adapter.verify(alg, pks[alg], message, bad), "flipped signature byte");
            assertFalse(adapter.verify(alg, pks[alg], bytes32(uint256(message) ^ 1), sigs[alg]), "other message");
            assertFalse(adapter.verify((alg + 1) % 3, pks[alg], message, sigs[alg]), "wrong algorithm id");
        }
    }

    /// @dev The account binds every message to (domain, chain id, address(this), hash), so the
    ///      raw vector signature over `message` does not authenticate `message` for the account.
    ///      This is the intended binding: a positive account level check with real signatures
    ///      needs a signer at test time (not wired in this harness).
    function test_accountWiredToRealAdapterUsesBoundMessage() public {
        PqDefaultAccount acct = new PqDefaultAccount(address(this));
        acct.initialize(adapter, pks[0], new VouchRegistry());
        assertEq(acct.isValidSignature(message, sigs[0]), bytes4(0xffffffff));
        assertTrue(acct.message1271(message) != message);
    }

    function _etch(address target, string memory path) private {
        vm.etch(target, vm.parseBytes(vm.readFile(path)));
    }
}
