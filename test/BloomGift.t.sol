// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;
import "../contracts/BloomGift.sol";

interface Vm {
    function deal(address, uint256) external;
    function prank(address) external;
    function warp(uint256) external;
    function expectRevert(bytes4) external;
}

contract BloomGiftTest {
    Vm constant vm = Vm(0x7109709ECfa91a80626fF3989D68f67F5b1DD12D);
    BloomGift bg;
    address sender = address(0xA11CE);
    address friend = address(0xB0B);

    function setUp() public {
        bg = new BloomGift();
        vm.deal(sender, 100 ether);
        vm.deal(friend, 1 ether);
    }

    function _hash(string memory c) internal pure returns (bytes32) {
        return keccak256(abi.encodePacked(c));
    }

    function testPlantAndClaim() public {
        vm.prank(sender);
        (uint256 id, ) = bg.plant{value: 5 ether}(_hash("petal-42"), 0, "happy birthday");
        require(id == 1 && bg.giftCount() == 1 && bg.totalPlanted() == 5 ether, "plant");
        uint256 before = friend.balance;
        vm.prank(friend);
        bg.claim(id, "petal-42");
        require(friend.balance == before + 5 ether, "claim amount");
        require(bg.totalClaimed() == 5 ether, "totalClaimed");
    }

    function testWrongCodeReverts() public {
        vm.prank(sender);
        (uint256 id, ) = bg.plant{value: 1 ether}(_hash("right"), 0, "");
        vm.prank(friend);
        vm.expectRevert(BloomGift.BadCode.selector);
        bg.claim(id, "wrong");
    }

    function testDoubleClaimReverts() public {
        vm.prank(sender);
        (uint256 id, ) = bg.plant{value: 1 ether}(_hash("once"), 0, "");
        vm.prank(friend);
        bg.claim(id, "once");
        vm.prank(friend);
        vm.expectRevert(BloomGift.NotPlanted.selector);
        bg.claim(id, "once");
    }

    function testZeroAmountReverts() public {
        vm.prank(sender);
        vm.expectRevert(BloomGift.ZeroAmount.selector);
        bg.plant(_hash("x"), 0, "");
    }

    function testRefundAfterExpiryOnlySender() public {
        vm.prank(sender);
        (uint256 id, ) = bg.plant{value: 2 ether}(_hash("later"), 3600, "");
        vm.prank(sender);
        vm.expectRevert(BloomGift.NotExpired.selector);
        bg.refund(id);
        vm.warp(block.timestamp + 3601);
        vm.prank(friend);
        vm.expectRevert(BloomGift.NotSender.selector);
        bg.refund(id);
        uint256 before = sender.balance;
        vm.prank(sender);
        bg.refund(id);
        require(sender.balance == before + 2 ether, "refund amount");
    }

    function testClaimAfterExpiryReverts() public {
        vm.prank(sender);
        (uint256 id, ) = bg.plant{value: 1 ether}(_hash("old"), 60, "");
        vm.warp(block.timestamp + 61);
        vm.prank(friend);
        vm.expectRevert(BloomGift.Expired.selector);
        bg.claim(id, "old");
    }

    function testRarityDistribution() public {
        uint256 golden; uint256 bloom; uint256 sprout;
        for (uint256 i = 0; i < 200; i++) {
            vm.prank(sender);
            (, BloomGift.Rarity r) = bg.plant{value: 0.01 ether}(
                keccak256(abi.encodePacked("code", i)), 0, "");
            if (r == BloomGift.Rarity.Golden) golden++;
            else if (r == BloomGift.Rarity.Bloom) bloom++;
            else sprout++;
        }
        require(golden > 0 && golden < 30, "golden ~5%");
        require(bloom > 20 && bloom < 80, "bloom ~25%");
        require(sprout > 100, "sprout ~70%");
    }
}
