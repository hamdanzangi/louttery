// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Lottery {
    address public manager;
    address payable[] public participants;

    constructor() {
        manager = msg.sender;
    }

    receive() external payable {
        require(msg.value == 1 ether, "Must send exactly 1 Ether");
        participants.push(payable(msg.sender));
    }

    function getBalance() public view returns (uint256) {
        require(msg.sender == manager, "Only manager can check balance");
        return address(this).balance;
    }

    function random() private view returns (uint256) {
        return uint256(
            keccak256(
                abi.encodePacked(
                    block.prevrandao,
                    block.timestamp,
                    participants.length
                )
            )
        );
    }

    function selectWinner() public {
        require(msg.sender == manager, "Only manager can select winner");
        require(participants.length >= 3, "At least 3 participants required");

        uint256 index = random() % participants.length;
        address payable winner = participants[index];

        (bool success, ) = winner.call{value: address(this).balance}("");
        require(success, "Transfer failed");

        participants = new address payable[](0);
    }
}