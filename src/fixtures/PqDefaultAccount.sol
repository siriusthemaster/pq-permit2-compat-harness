// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {IERC1271} from "../interfaces/IERC1271.sol";
import {IPqVerifier, PqAlg} from "../interfaces/IPqVerifier.sol";
import {VouchRegistry} from "../verifiers/VouchRegistry.sol";

/// @title PqDefaultAccount (fixture 4 and the migration target of fixtures 1 to 3)
/// @author Sirius (@siriusthemaster)
/// @notice Post quantum default account model. It holds no ECDSA key. It authenticates with
///         leanSPHINCS by default and can switch its authenticator to SLH-DSA or ML-DSA with a
///         signature by the current authenticator. Every message it authenticates is bound to
///         a purpose domain, the chain id and address(this), so a signature for account A does
///         not authenticate account B even when both use the same PQ key.
///         Migration model: the harness etches this runtime onto the address of fixture 1, 2
///         or 3 and calls initialize from the migrator in the same step. That stands in for a
///         protocol level conversion to a default account; it is not EIP-8141 code.
///         Test fixture only.
contract PqDefaultAccount is IERC1271 {
    error NotMigrator();
    error AlreadyInitialized();
    error BadAlgorithm(uint8 alg);
    error BadPqSignature();

    event AuthenticatorSet(uint8 alg, bytes32 pkHash, uint256 configNonce);

    bytes32 public constant DOMAIN_1271 = keccak256("pq-permit2-harness.erc1271.v1");
    bytes32 public constant DOMAIN_VOUCH = keccak256("pq-permit2-harness.vouch.v1");
    bytes32 public constant DOMAIN_SET_AUTH = keccak256("pq-permit2-harness.set-authenticator.v1");

    address public immutable migrator;

    bool public initialized;
    uint8 public alg;
    IPqVerifier public verifier;
    uint256 public configNonce;
    bytes public pk;

    constructor(address migrator_) {
        migrator = migrator_;
    }

    /// @notice One shot setup at migration. Starts on leanSPHINCS and retires the ECDSA path of
    ///         this address in the local ECRECOVER model (only style V sees that rule).
    function initialize(IPqVerifier verifier_, bytes calldata leanPk, VouchRegistry registry) external {
        if (msg.sender != migrator) revert NotMigrator();
        if (initialized) revert AlreadyInitialized();
        if (leanPk.length != PqAlg.pkLen(PqAlg.LEAN)) revert BadAlgorithm(PqAlg.LEAN);
        initialized = true;
        verifier = verifier_;
        alg = PqAlg.LEAN;
        pk = leanPk;
        registry.retireEcdsa();
        emit AuthenticatorSet(PqAlg.LEAN, keccak256(leanPk), 0);
    }

    // ------------------------------------------------------------------ ERC-1271

    function isValidSignature(bytes32 hash, bytes calldata signature) external view returns (bytes4) {
        return _auth(message1271(hash), signature) ? IERC1271.isValidSignature.selector : bytes4(0xffffffff);
    }

    // ------------------------------------------------------------------ vouch (style V model)

    /// @notice Vouch for exactly `hash` in the local registry model. Anyone may submit (for
    ///         example a relayer), but only a PQ signature by the account over this
    ///         (registry, hash) pair authorises it.
    function vouch(VouchRegistry registry, bytes32 hash, bytes calldata signature) external {
        if (!_auth(messageVouch(registry, hash), signature)) revert BadPqSignature();
        registry.vouch(hash);
    }

    // ------------------------------------------------------------------ authenticator switch

    function setAuthenticator(uint8 newAlg, bytes calldata newPk, bytes calldata signature) external {
        if (newAlg > PqAlg.ML || newPk.length != PqAlg.pkLen(newAlg)) revert BadAlgorithm(newAlg);
        if (!_auth(messageSetAuth(newAlg, newPk), signature)) revert BadPqSignature();
        uint256 n = ++configNonce;
        alg = newAlg;
        pk = newPk;
        emit AuthenticatorSet(newAlg, keccak256(newPk), n);
    }

    // ------------------------------------------------------------------ messages

    function message1271(bytes32 hash) public view returns (bytes32) {
        return keccak256(abi.encode(DOMAIN_1271, block.chainid, address(this), hash));
    }

    function messageVouch(VouchRegistry registry, bytes32 hash) public view returns (bytes32) {
        return keccak256(abi.encode(DOMAIN_VOUCH, block.chainid, address(this), address(registry), hash));
    }

    function messageSetAuth(uint8 newAlg, bytes calldata newPk) public view returns (bytes32) {
        return
            keccak256(abi.encode(DOMAIN_SET_AUTH, block.chainid, address(this), configNonce, newAlg, keccak256(newPk)));
    }

    function _auth(bytes32 message, bytes calldata signature) internal view returns (bool) {
        if (!initialized) return false;
        try verifier.verify(alg, pk, message, signature) returns (bool ok) {
            return ok;
        } catch {
            return false;
        }
    }
}
