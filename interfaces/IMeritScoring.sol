// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IMeritScoring {
    function latestScoreBps(bytes32 candidateId) external view returns (uint16);
    function latestRuleVersionHash(bytes32 candidateId) external view returns (bytes32);
}
