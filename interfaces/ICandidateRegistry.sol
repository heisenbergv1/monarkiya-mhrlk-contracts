// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

interface ICandidateRegistry {
    enum CandidateStatus {
        None,
        Registered,
        Disqualified,
        Selected,
        Removed
    }

    function candidateStatus(bytes32 candidateId) external view returns (CandidateStatus);
    function isCandidateActive(bytes32 candidateId) external view returns (bool);
    function hasCriticalDisqualification(bytes32 candidateId) external view returns (bool);
    function setSelected(bytes32 candidateId) external;
}
