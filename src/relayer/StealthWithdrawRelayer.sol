// SPDX-License-Identifier: MIT
pragma solidity ^0.8.28;

import {MockPermit2} from "../mocks/MockPermit2.sol";
import {MockERC20Permit} from "../mocks/MockERC20Permit.sol";

/// @title StealthWithdrawRelayer
/// @author Sirius (@siriusthemaster)
/// @notice Relayed withdrawal from a stealth account that holds tokens but no gas. A relayer
///         operator submits the stealth account's permit, this contract pulls amount plus fee,
///         pays the recipient and pays the fee to the operator. Two authorisation paths:
///         - Permit2 SignatureTransfer with a witness: the signature commits to recipient,
///           amount, fee and feeTo, so the operator cannot change any of them.
///         - ERC-2612 permit: the signature commits only to spender (this contract), value and
///           deadline. Recipient and fee split come from the call, so this path trusts the
///           party that submits it. Kept to show the difference.
///         Test harness only.
contract StealthWithdrawRelayer {
    struct Withdrawal {
        address recipient;
        uint256 amount;
        uint256 fee;
        address feeTo;
    }

    bytes32 public constant WITHDRAWAL_TYPEHASH =
        keccak256("Withdrawal(address recipient,uint256 amount,uint256 fee,address feeTo)");
    string public constant WITNESS_TYPE_STRING =
        "Withdrawal witness)TokenPermissions(address token,uint256 amount)Withdrawal(address recipient,uint256 amount,uint256 fee,address feeTo)";

    MockPermit2 public immutable permit2;

    error TransferFailed();

    event Withdrawn(address indexed stealth, address indexed recipient, uint256 amount, uint256 fee, address feeTo);

    constructor(MockPermit2 permit2_) {
        permit2 = permit2_;
    }

    function witnessHash(Withdrawal calldata w) public pure returns (bytes32) {
        return keccak256(abi.encode(WITHDRAWAL_TYPEHASH, w.recipient, w.amount, w.fee, w.feeTo));
    }

    function withdrawPermit2(
        address stealth,
        address token,
        uint256 nonce,
        uint256 deadline,
        Withdrawal calldata w,
        bytes calldata signature
    ) external {
        uint256 total = w.amount + w.fee;
        permit2.permitWitnessTransferFrom(
            MockPermit2.PermitTransferFrom(MockPermit2.TokenPermissions(token, total), nonce, deadline),
            MockPermit2.SignatureTransferDetails(address(this), total),
            stealth,
            witnessHash(w),
            WITNESS_TYPE_STRING,
            signature
        );
        if (!MockERC20Permit(token).transfer(w.recipient, w.amount)) revert TransferFailed();
        if (w.fee != 0 && !MockERC20Permit(token).transfer(w.feeTo, w.fee)) revert TransferFailed();
        emit Withdrawn(stealth, w.recipient, w.amount, w.fee, w.feeTo);
    }

    function withdraw2612(
        address stealth,
        MockERC20Permit token,
        uint256 deadline,
        Withdrawal calldata w,
        uint8 v,
        bytes32 r,
        bytes32 s
    ) external {
        token.permit(stealth, address(this), w.amount + w.fee, deadline, v, r, s);
        // Intentional: this ERC-2612 path does not bind recipient or fee split, which is the
        // weakness the harness demonstrates (see test_erc2612PathDoesNotBindRecipient).
        // slither-disable-next-line arbitrary-send-erc20-permit,arbitrary-send-erc20,unchecked-transfer
        token.transferFrom(stealth, w.recipient, w.amount);
        // slither-disable-next-line arbitrary-send-erc20-permit,arbitrary-send-erc20,unchecked-transfer
        if (w.fee != 0) token.transferFrom(stealth, w.feeTo, w.fee);
        emit Withdrawn(stealth, w.recipient, w.amount, w.fee, w.feeTo);
    }

    /// @notice Same as withdraw2612 through the `bytes` signature overload, so an ERC-1271
    ///         account can authorise with a signature longer than 65 bytes.
    function withdraw2612Bytes(
        address stealth,
        MockERC20Permit token,
        uint256 deadline,
        Withdrawal calldata w,
        bytes calldata signature
    ) external {
        token.permit(stealth, address(this), w.amount + w.fee, deadline, signature);
        // Intentional: same unbound ERC-2612 path as withdraw2612, kept to show the difference.
        // slither-disable-next-line arbitrary-send-erc20-permit,arbitrary-send-erc20,unchecked-transfer
        token.transferFrom(stealth, w.recipient, w.amount);
        // slither-disable-next-line arbitrary-send-erc20-permit,arbitrary-send-erc20,unchecked-transfer
        if (w.fee != 0) token.transferFrom(stealth, w.feeTo, w.fee);
        emit Withdrawn(stealth, w.recipient, w.amount, w.fee, w.feeTo);
    }
}
