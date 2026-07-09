// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface IEvidenceRegistry {
    function verifiedEvidenceCount(bytes32 candidateId) external view returns (uint256);
}
