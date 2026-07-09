// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MhrlkAccess} from "./MhrlkAccess.sol";
import {ICandidateRegistry} from "../interfaces/ICandidateRegistry.sol";
import {IEvidenceRegistry} from "../interfaces/IEvidenceRegistry.sol";
import {IMeritScoring} from "../interfaces/IMeritScoring.sol";

/// @title ImperialSelection
/// @notice Deterministic selection gate for MVP. It must reflect monarkiya-mhrlk-protocol.
contract ImperialSelection is MhrlkAccess {
    uint16 public minimumScoreBps = 8_500;
    uint256 public minimumVerifiedEvidence = 1;
    bytes32 public activeRuleVersionHash;

    ICandidateRegistry public immutable candidateRegistry;
    IEvidenceRegistry public immutable evidenceRegistry;
    IMeritScoring public immutable meritScoring;

    event SelectionThresholdsUpdated(uint16 minimumScoreBps, uint256 minimumVerifiedEvidence);
    event ActiveRuleVersionUpdated(bytes32 indexed activeRuleVersionHash);
    event CandidateSelected(
        bytes32 indexed candidateId,
        uint16 scoreBps,
        bytes32 indexed ruleVersionHash,
        uint256 verifiedEvidenceCount
    );

    error CandidateInactive();
    error CandidateDisqualified();
    error ScoreTooLow();
    error EvidenceInsufficient();
    error RuleVersionMismatch();
    error InvalidThreshold();
    error InvalidHash();

    constructor(address candidateRegistryAddress, address evidenceRegistryAddress, address meritScoringAddress) {
        if (
            candidateRegistryAddress == address(0) || evidenceRegistryAddress == address(0)
                || meritScoringAddress == address(0)
        ) revert ZeroAddress();

        candidateRegistry = ICandidateRegistry(candidateRegistryAddress);
        evidenceRegistry = IEvidenceRegistry(evidenceRegistryAddress);
        meritScoring = IMeritScoring(meritScoringAddress);
    }

    function setSelectionThresholds(uint16 newMinimumScoreBps, uint256 newMinimumVerifiedEvidence)
        external
        onlyProtocolAdmin
    {
        if (newMinimumScoreBps > 10_000) revert InvalidThreshold();
        minimumScoreBps = newMinimumScoreBps;
        minimumVerifiedEvidence = newMinimumVerifiedEvidence;
        emit SelectionThresholdsUpdated(newMinimumScoreBps, newMinimumVerifiedEvidence);
    }

    function setActiveRuleVersionHash(bytes32 newActiveRuleVersionHash) external onlyProtocolAdmin {
        if (newActiveRuleVersionHash == bytes32(0)) revert InvalidHash();
        activeRuleVersionHash = newActiveRuleVersionHash;
        emit ActiveRuleVersionUpdated(newActiveRuleVersionHash);
    }

    function canSelect(bytes32 candidateId) public view returns (bool) {
        if (!candidateRegistry.isCandidateActive(candidateId)) return false;
        if (candidateRegistry.hasCriticalDisqualification(candidateId)) return false;
        if (meritScoring.latestScoreBps(candidateId) < minimumScoreBps) return false;
        if (evidenceRegistry.verifiedEvidenceCount(candidateId) < minimumVerifiedEvidence) return false;
        if (activeRuleVersionHash != bytes32(0) && meritScoring.latestRuleVersionHash(candidateId) != activeRuleVersionHash) {
            return false;
        }
        return true;
    }

    function selectCandidate(bytes32 candidateId) external onlyProtocolAdmin {
        if (!candidateRegistry.isCandidateActive(candidateId)) revert CandidateInactive();
        if (candidateRegistry.hasCriticalDisqualification(candidateId)) revert CandidateDisqualified();

        uint16 scoreBps = meritScoring.latestScoreBps(candidateId);
        if (scoreBps < minimumScoreBps) revert ScoreTooLow();

        uint256 evidenceCount = evidenceRegistry.verifiedEvidenceCount(candidateId);
        if (evidenceCount < minimumVerifiedEvidence) revert EvidenceInsufficient();

        bytes32 ruleVersionHash = meritScoring.latestRuleVersionHash(candidateId);
        if (activeRuleVersionHash != bytes32(0) && ruleVersionHash != activeRuleVersionHash) {
            revert RuleVersionMismatch();
        }

        candidateRegistry.setSelected(candidateId);
        emit CandidateSelected(candidateId, scoreBps, ruleVersionHash, evidenceCount);
    }
}
