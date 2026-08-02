// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

contract Lottery {
    address public manager;
    address payable[] public participants;

    constructor() {
        manager = msg.sender; // Deploy karne wala manager banega
    }

    // Participants 1 ETH bhej kar lottery join karte hain
    receive() external payable {
        require(msg.value == 1 ether, "Must send exactly 1 Ether");
        participants.push(payable(msg.sender));
    }

    // Contract ka balance check karne ke liye (Only Manager)
    function getBalance() public view returns (uint256) {
        require(msg.sender == manager, "Only manager can check balance");
        return address(this).balance;
    }

    // Random number generation helper
    function random() private view returns (uint256) {
        return uint256(
            keccak256(
                abi.encodePacked(
                    block.prevrandao, // Modern Solidity mein block.difficulty ki jagah block.prevrandao use hota hai
                    block.timestamp,
                    participants.length
                )
            )
        );
    }

    // Winner select karke saara ETH usko transfer karna (Only Manager)
    function selectWinner() public {
        require(msg.sender == manager, "Only manager can select winner");
        require(participants.length >= 3, "At least 3 participants required");

        uint256 index = random() % participants.length;
        address payable winner = participants[index];

        // Winner ko saara balance transfer karna
        winner.transfer(getBalance());

        // Next round ke liye participants list ko reset karna
        participants = new address payable[](0);
    }
}