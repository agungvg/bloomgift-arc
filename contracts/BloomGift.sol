// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

/// @title BloomGift — gift USDC on Arc, recipient opens a blind bloom.
/// @notice On Arc, USDC is the native gas token, so a gift is escrowed as
///         native value (18-decimal representation). The sender commits only
///         keccak256(claimCode); the recipient claims with the code from a
///         share link — no account, no address needed up front.
/// @dev Rarity is derived from the committed hash + gift id (never
///      block.prevrandao, which Arc disables). Rarity is cosmetic: it never
///      changes the amount the recipient receives.
contract BloomGift {
    enum Rarity { Sprout, Bloom, Golden }
    enum State { None, Planted, Claimed, Refunded }

    struct Gift {
        address sender;
        uint256 amount;      // native USDC, 18 decimals
        bytes32 codeHash;    // keccak256(abi.encodePacked(claimCode))
        uint64 plantedAt;
        uint64 expiresAt;
        Rarity rarity;
        State state;
        string note;
    }

    uint256 public nextId = 1;
    uint256 public totalPlanted;
    uint256 public totalClaimed;
    uint256 public giftCount;
    mapping(uint256 => Gift) public gifts;

    event Planted(uint256 indexed id, address indexed sender, uint256 amount, Rarity rarity, uint64 expiresAt);
    event Claimed(uint256 indexed id, address indexed recipient, uint256 amount, Rarity rarity);
    event Refunded(uint256 indexed id, address indexed sender, uint256 amount);

    error ZeroAmount();
    error BadCode();
    error NotPlanted();
    error Expired();
    error NotExpired();
    error NotSender();
    error TransferFailed();
    error NoteTooLong();

    /// @notice Plant a gift. `codeHash` = keccak256(abi.encodePacked(code)).
    /// @param ttlSeconds Seconds until the sender may refund (0 = 30 days).
    function plant(bytes32 codeHash, uint64 ttlSeconds, string calldata note)
        external
        payable
        returns (uint256 id, Rarity rarity)
    {
        if (msg.value == 0) revert ZeroAmount();
        if (bytes(note).length > 80) revert NoteTooLong();
        id = nextId++;
        rarity = _rarity(codeHash, id);
        uint64 ttl = ttlSeconds == 0 ? 30 days : ttlSeconds;
        gifts[id] = Gift({
            sender: msg.sender,
            amount: msg.value,
            codeHash: codeHash,
            plantedAt: uint64(block.timestamp),
            expiresAt: uint64(block.timestamp) + ttl,
            rarity: rarity,
            state: State.Planted,
            note: note
        });
        totalPlanted += msg.value;
        giftCount++;
        emit Planted(id, msg.sender, msg.value, rarity, gifts[id].expiresAt);
    }

    /// @notice Open the bloom: claim with the code from the gift link.
    function claim(uint256 id, string calldata code) external {
        Gift storage g = gifts[id];
        if (g.state != State.Planted) revert NotPlanted();
        if (block.timestamp > g.expiresAt) revert Expired();
        if (keccak256(abi.encodePacked(code)) != g.codeHash) revert BadCode();
        g.state = State.Claimed;
        totalClaimed += g.amount;
        (bool ok, ) = payable(msg.sender).call{value: g.amount}("");
        if (!ok) revert TransferFailed();
        emit Claimed(id, msg.sender, g.amount, g.rarity);
    }

    /// @notice Sender reclaims an unopened gift after expiry.
    function refund(uint256 id) external {
        Gift storage g = gifts[id];
        if (g.state != State.Planted) revert NotPlanted();
        if (msg.sender != g.sender) revert NotSender();
        if (block.timestamp <= g.expiresAt) revert NotExpired();
        g.state = State.Refunded;
        (bool ok, ) = payable(g.sender).call{value: g.amount}("");
        if (!ok) revert TransferFailed();
        emit Refunded(id, g.sender, g.amount);
    }

    function getGift(uint256 id)
        external
        view
        returns (address sender, uint256 amount, uint64 expiresAt, Rarity rarity, State state, string memory note)
    {
        Gift storage g = gifts[id];
        return (g.sender, g.amount, g.expiresAt, g.rarity, g.state, g.note);
    }

    /// @dev 70% Sprout / 25% Bloom / 5% Golden. Cosmetic only.
    function _rarity(bytes32 codeHash, uint256 id) internal pure returns (Rarity) {
        uint256 roll = uint256(keccak256(abi.encodePacked(codeHash, id))) % 100;
        if (roll < 5) return Rarity.Golden;
        if (roll < 30) return Rarity.Bloom;
        return Rarity.Sprout;
    }
}
