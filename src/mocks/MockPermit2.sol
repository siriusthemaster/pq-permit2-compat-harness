// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {Style, SigCheck} from "../verifiers/SigCheck.sol";
import {VouchRegistry} from "../verifiers/VouchRegistry.sol";
import {MockERC20Permit} from "./MockERC20Permit.sol";

/// @title MockPermit2
/// @author Sirius (@siriusthemaster)
/// @notice Permit2 style mock with AllowanceTransfer PermitSingle and SignatureTransfer
///         PermitTransferFrom. Type hashes, domain and nonce rules follow Uniswap Permit2;
///         only the signature check is swapped for one of the harness verifier styles.
///         Note: the real Permit2 SignatureVerification is style M. Test mock only.
contract MockPermit2 {
    error SignatureExpired(uint256 deadline);
    error InvalidNonce();
    error InvalidSigner();
    error InvalidAmount(uint256 maxAmount);
    error AllowanceExpired(uint256 deadline);
    error InsufficientAllowance(uint256 amount);

    struct PermitDetails {
        address token;
        uint160 amount;
        uint48 expiration;
        uint48 nonce;
    }

    struct PermitSingle {
        PermitDetails details;
        address spender;
        uint256 sigDeadline;
    }

    struct TokenPermissions {
        address token;
        uint256 amount;
    }

    struct PermitTransferFrom {
        TokenPermissions permitted;
        uint256 nonce;
        uint256 deadline;
    }

    struct SignatureTransferDetails {
        address to;
        uint256 requestedAmount;
    }

    struct PackedAllowance {
        uint160 amount;
        uint48 expiration;
        uint48 nonce;
    }

    bytes32 public constant PERMIT_DETAILS_TYPEHASH =
        keccak256("PermitDetails(address token,uint160 amount,uint48 expiration,uint48 nonce)");
    bytes32 public constant PERMIT_SINGLE_TYPEHASH = keccak256(
        "PermitSingle(PermitDetails details,address spender,uint256 sigDeadline)PermitDetails(address token,uint160 amount,uint48 expiration,uint48 nonce)"
    );
    bytes32 public constant TOKEN_PERMISSIONS_TYPEHASH = keccak256("TokenPermissions(address token,uint256 amount)");
    bytes32 public constant PERMIT_TRANSFER_FROM_TYPEHASH = keccak256(
        "PermitTransferFrom(TokenPermissions permitted,address spender,uint256 nonce,uint256 deadline)TokenPermissions(address token,uint256 amount)"
    );
    string public constant PERMIT_WITNESS_TRANSFER_FROM_TYPEHASH_STUB =
        "PermitWitnessTransferFrom(TokenPermissions permitted,address spender,uint256 nonce,uint256 deadline,";
    bytes32 internal constant DOMAIN_TYPEHASH =
        keccak256("EIP712Domain(string name,uint256 chainId,address verifyingContract)");
    bytes32 internal constant NAME_HASH = keccak256("Permit2");

    Style public immutable style;
    VouchRegistry public immutable registry;

    mapping(address owner => mapping(address token => mapping(address spender => PackedAllowance))) public allowance;
    mapping(address owner => mapping(uint256 wordPos => uint256 bitmap)) public nonceBitmap;

    constructor(Style style_, VouchRegistry registry_) {
        style = style_;
        registry = registry_;
    }

    function DOMAIN_SEPARATOR() public view returns (bytes32) {
        return keccak256(abi.encode(DOMAIN_TYPEHASH, NAME_HASH, block.chainid, address(this)));
    }

    // ---------------------------------------------------------------- AllowanceTransfer

    function permit(address owner, PermitSingle calldata permitSingle, bytes calldata signature) external {
        if (block.timestamp > permitSingle.sigDeadline) revert SignatureExpired(permitSingle.sigDeadline);
        PermitDetails calldata d = permitSingle.details;
        PackedAllowance storage a = allowance[owner][d.token][permitSingle.spender];
        if (a.nonce != d.nonce) revert InvalidNonce();

        bytes32 structHash = keccak256(
            abi.encode(
                PERMIT_SINGLE_TYPEHASH,
                keccak256(abi.encode(PERMIT_DETAILS_TYPEHASH, d)),
                permitSingle.spender,
                permitSingle.sigDeadline
            )
        );
        _verify(owner, structHash, signature);

        a.amount = d.amount;
        a.expiration = d.expiration == 0 ? uint48(block.timestamp) : d.expiration;
        unchecked {
            a.nonce = d.nonce + 1;
        }
    }

    function transferFrom(address from, address to, uint160 amount, address token) external {
        PackedAllowance storage a = allowance[from][token][msg.sender];
        if (block.timestamp > a.expiration) revert AllowanceExpired(a.expiration);
        if (a.amount != type(uint160).max) {
            if (amount > a.amount) revert InsufficientAllowance(a.amount);
            unchecked {
                a.amount -= amount;
            }
        }
        // As in Permit2: `from` granted this allowance to msg.sender, checked above.
        // slither-disable-next-line arbitrary-send-erc20,unchecked-transfer
        MockERC20Permit(token).transferFrom(from, to, amount);
    }

    // ---------------------------------------------------------------- SignatureTransfer

    function permitTransferFrom(
        PermitTransferFrom calldata permit_,
        SignatureTransferDetails calldata transferDetails,
        address owner,
        bytes calldata signature
    ) external {
        if (block.timestamp > permit_.deadline) {
            revert SignatureExpired(permit_.deadline);
        }
        if (transferDetails.requestedAmount > permit_.permitted.amount) revert InvalidAmount(permit_.permitted.amount);
        _useUnorderedNonce(owner, permit_.nonce);

        bytes32 structHash = keccak256(
            abi.encode(
                PERMIT_TRANSFER_FROM_TYPEHASH,
                keccak256(abi.encode(TOKEN_PERMISSIONS_TYPEHASH, permit_.permitted)),
                msg.sender,
                permit_.nonce,
                permit_.deadline
            )
        );
        _verify(owner, structHash, signature);

        // As in Permit2: `owner` is authorised by the signature checked above.
        // slither-disable-next-line arbitrary-send-erc20,unchecked-transfer
        MockERC20Permit(permit_.permitted.token)
            .transferFrom(owner, transferDetails.to, transferDetails.requestedAmount);
    }

    /// @notice SignatureTransfer with a witness, as in Uniswap Permit2: the signed struct also
    ///         commits to `witness` under the caller supplied type string (added in D-413).
    function permitWitnessTransferFrom(
        PermitTransferFrom calldata permit_,
        SignatureTransferDetails calldata transferDetails,
        address owner,
        bytes32 witness,
        string calldata witnessTypeString,
        bytes calldata signature
    ) external {
        if (block.timestamp > permit_.deadline) revert SignatureExpired(permit_.deadline);
        if (transferDetails.requestedAmount > permit_.permitted.amount) revert InvalidAmount(permit_.permitted.amount);
        _useUnorderedNonce(owner, permit_.nonce);

        bytes32 typeHash = keccak256(abi.encodePacked(PERMIT_WITNESS_TRANSFER_FROM_TYPEHASH_STUB, witnessTypeString));
        bytes32 structHash = keccak256(
            abi.encode(
                typeHash,
                keccak256(abi.encode(TOKEN_PERMISSIONS_TYPEHASH, permit_.permitted)),
                msg.sender,
                permit_.nonce,
                permit_.deadline,
                witness
            )
        );
        _verify(owner, structHash, signature);

        // As in Permit2: `owner` is authorised by the signature checked above.
        // slither-disable-next-line arbitrary-send-erc20,unchecked-transfer
        MockERC20Permit(permit_.permitted.token)
            .transferFrom(owner, transferDetails.to, transferDetails.requestedAmount);
    }

    // ---------------------------------------------------------------- nonce invalidation

    /// @notice As in Permit2: the owner burns unordered nonces (bits set in `mask`).
    function invalidateUnorderedNonces(uint256 wordPos, uint256 mask) external {
        nonceBitmap[msg.sender][wordPos] |= mask;
    }

    /// @notice As in Permit2: the owner moves the ordered allowance nonce forward.
    function invalidateNonces(address token, address spender_, uint48 newNonce) external {
        PackedAllowance storage a = allowance[msg.sender][token][spender_];
        if (newNonce <= a.nonce || newNonce - a.nonce > type(uint16).max) revert InvalidNonce();
        a.nonce = newNonce;
    }

    // ---------------------------------------------------------------- internal

    function _verify(address owner, bytes32 structHash, bytes calldata signature) internal view {
        bytes32 digest = keccak256(abi.encodePacked("\x19\x01", DOMAIN_SEPARATOR(), structHash));
        if (!SigCheck.isValid(style, registry, owner, digest, signature)) revert InvalidSigner();
    }

    function _useUnorderedNonce(address from, uint256 nonce) internal {
        uint256 wordPos = nonce >> 8;
        uint256 bit = 1 << (nonce & 0xff);
        uint256 flipped = nonceBitmap[from][wordPos] ^= bit;
        if (flipped & bit == 0) revert InvalidNonce();
    }
}
