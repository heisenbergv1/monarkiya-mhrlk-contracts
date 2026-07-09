// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MhrlkAccess} from "./MhrlkAccess.sol";
import {ICandidateRegistry} from "../interfaces/ICandidateRegistry.sol";

/// @title MeritScoring
/// @notice Anchors deterministic merit scores and their protocol rule version.
contract MeritScoring is MhrlkAccess {
    struct ScoreRecord {
        bytes32 candidateId;
        uint16 scoreBps;
        bytes32 ruleVersionHash;
        bytes32 evidenceRoot;
        bytes32 mathProofHash;
        string explanationURI;
        address submittedBy;
        uint256 submittedAt;
    }

    ICandidateRegistry public immutable candidateRegistry;

    mapping(bytes32 => ScoreRecord) private latestScores;
    mapping(bytes32 => ScoreRecord[]) private scoreHistory;

    event ScoreSubmitted(
        bytes32 indexed candidateId,
        uint16 scoreBps,
        bytes32 indexed ruleVersionHash,
        bytes32 indexed evidenceRoot,
        bytes32 mathProofHash,
        string explanationURI,
        address submittedBy
    );

    error CandidateInactive();
    error InvalidScore();
    error InvalidHash();
    error ScoreNotFound();

    constructor(address candidateRegistryAddress) {
        if (candidateRegistryAddress == address(0)) revert ZeroAddress();
        candidateRegistry = ICandidateRegistry(candidateRegistryAddress);
    }

    function submitScore(
        bytes32 candidateId,
        uint16 scoreBps,
        bytes32 ruleVersionHash,
        bytes32 evidenceRoot,
        bytes32 mathProofHash,
        string calldata explanationURI
    ) external onlyScoreOracle {
        if (!candidateRegistry.isCandidateActive(candidateId)) revert CandidateInactive();
        if (scoreBps > 10_000) revert InvalidScore();
        if (ruleVersionHash == bytes32(0) || evidenceRoot == bytes32(0)) revert InvalidHash();

        ScoreRecord memory record = ScoreRecord({
            candidateId: candidateId,
            scoreBps: scoreBps,
            ruleVersionHash: ruleVersionHash,
            evidenceRoot: evidenceRoot,
            mathProofHash: mathProofHash,
            explanationURI: explanationURI,
            submittedBy: msg.sender,
            submittedAt: block.timestamp
        });

        latestScores[candidateId] = record;
        scoreHistory[candidateId].push(record);

        emit ScoreSubmitted(
            candidateId,
            scoreBps,
            ruleVersionHash,
            evidenceRoot,
            mathProofHash,
            explanationURI,
            msg.sender
        );
    }

    function latestScore(bytes32 candidateId) external view returns (ScoreRecord memory record) {
        record = latestScores[candidateId];
        if (record.ruleVersionHash == bytes32(0)) revert ScoreNotFound();
    }

    function latestScoreBps(bytes32 candidateId) external view returns (uint16) {
        return latestScores[candidateId].scoreBps;
    }

    function latestRuleVersionHash(bytes32 candidateId) external view returns (bytes32) {
        return latestScores[candidateId].ruleVersionHash;
    }

    function scoreHistoryLength(bytes32 candidateId) external view returns (uint256) {
        return scoreHistory[candidateId].length;
    }

    function scoreHistoryAt(bytes32 candidateId, uint256 index) external view returns (ScoreRecord memory) {
        return scoreHistory[candidateId][index];
    }
}
