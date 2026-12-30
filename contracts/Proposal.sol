// SPDX-License-Identifier: Apache-2.0
pragma solidity ^0.8.24;

import "./TokenWeightedVoting.sol";
import "./Treasury.sol";

contract Proposal {
    struct Data {
        uint256 id;
        string json;          // JSON‑encoded proposal payload
        uint256 start;        // block timestamp when voting opens
        uint256 end;          // block timestamp when voting closes
        bool executed;
    }

    uint256 public nextId;
    mapping(uint256 => Data) public proposals;
    TokenWeightedVoting public voting;
    Treasury public treasury;

    event ProposalCreated(uint256 indexed id, string json);
    event ProposalExecuted(uint256 indexed id, bool passed);

    constructor(address _voting, address _treasury) {
        require(_voting != address(0) && _treasury != address(0), "zero address");
        voting = TokenWeightedVoting(_voting);
        treasury = Treasury(payable(_treasury));
    }

    function create(string calldata json, uint256 votingPeriod) external {
        require(votingPeriod > 0, "voting period required");
        uint256 id = nextId++;
        proposals[id] = Data({
            id: id,
            json: json,
            start: block.timestamp,
            end: block.timestamp + votingPeriod,
            executed: false
        });
        emit ProposalCreated(id, json);
    }

    function execute(uint256 id) external {
        require(id < nextId, "no proposal");
        Data storage p = proposals[id];
        require(block.timestamp > p.end, "Voting still open");
        require(!p.executed, "Already executed");

        bool passed = voting.isPassed(id);
        // A passed vote never moves treasury funds by itself: recipient/amount
        // are not decoded from JSON on-chain. Treasury owners must separately
        // propose/approve/execute with an explicit recipient (multisig threshold).
        p.executed = true;
        emit ProposalExecuted(id, passed);
    }
}
