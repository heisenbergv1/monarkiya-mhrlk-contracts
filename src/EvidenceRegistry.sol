// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MhrlkAccess} from "./MhrlkAccess.sol";
import {ICandidateRegistry} from "../interfaces/ICandidateRegistry.sol";

/// @title EvidenceRegistry
/// @notice Stores evidence hashes and verification outcomes. Raw evidence must stay off-chain.
contract EvidenceRegistry is MhrlkAccess {
    enum EvidenceStatus {
        None,
        Submitted,
        Verified,
        Rejected,
        Revoked
    }

    struct EvidenceRecord {
        bytes32 evidenceId;
        bytes32 candidateId;
        bytes32 evidenceHash;
        string evidenceURI;
        EvidenceStatus status;
        address submittedBy;
        address reviewedBy;
        uint256 submittedAt;
        uint256 reviewedAt;
    }

    ICandidateRegistry public immutable candidateRegistry;

    mapping(bytes32 => EvidenceRecord) private evidenceRecords;
    mapping(bytes32 => uint256) public verifiedEvidenceCount;

    event EvidenceSubmitted(
        bytes32 indexed candidateId,
        bytes32 indexed evidenceId,
        bytes32 indexed evidenceHash,
        string evidenceURI,
        address submittedBy
    );
    event EvidenceReviewed(
        bytes32 indexed evidenceId,
        EvidenceStatus status,
        address indexed reviewedBy,
        string reasonURI
    );

    error CandidateInactive();
    error EvidenceAlreadyExists();
    error EvidenceNotFound();
    error InvalidHash();
    error InvalidStatus();

    constructor(address candidateRegistryAddress) {
        if (candidateRegistryAddress == address(0)) revert ZeroAddress();
        candidateRegistry = ICandidateRegistry(candidateRegistryAddress);
    }

    function submitEvidence(bytes32 candidateId, bytes32 evidenceHash, string calldata evidenceURI)
        external
        returns (bytes32 evidenceId)
    {
        if (!candidateRegistry.isCandidateActive(candidateId)) revert CandidateInactive();
        if (candidateId == bytes32(0) || evidenceHash == bytes32(0)) revert InvalidHash();

        evidenceId = keccak256(abi.encodePacked(candidateId, evidenceHash, msg.sender, block.chainid));
        if (evidenceRecords[evidenceId].status != EvidenceStatus.None) revert EvidenceAlreadyExists();

        evidenceRecords[evidenceId] = EvidenceRecord({
            evidenceId: evidenceId,
            candidateId: candidateId,
            evidenceHash: evidenceHash,
            evidenceURI: evidenceURI,
            status: EvidenceStatus.Submitted,
            submittedBy: msg.sender,
            reviewedBy: address(0),
            submittedAt: block.timestamp,
            reviewedAt: 0
        });

        emit EvidenceSubmitted(candidateId, evidenceId, evidenceHash, evidenceURI, msg.sender);
    }

    function reviewEvidence(bytes32 evidenceId, EvidenceStatus status, string calldata reasonURI) external onlyVerifier {
        EvidenceRecord storage record = _evidence(evidenceId);
        if (record.status != EvidenceStatus.Submitted) revert InvalidStatus();
        if (status != EvidenceStatus.Verified && status != EvidenceStatus.Rejected) revert InvalidStatus();

        record.status = status;
        record.reviewedBy = msg.sender;
        record.reviewedAt = block.timestamp;

        if (status == EvidenceStatus.Verified) {
            verifiedEvidenceCount[record.candidateId] += 1;
        }

        emit EvidenceReviewed(evidenceId, status, msg.sender, reasonURI);
    }

    function revokeEvidence(bytes32 evidenceId, string calldata reasonURI) external onlyVerifier {
        EvidenceRecord storage record = _evidence(evidenceId);
        if (record.status != EvidenceStatus.Verified) revert InvalidStatus();

        record.status = EvidenceStatus.Revoked;
        record.reviewedBy = msg.sender;
        record.reviewedAt = block.timestamp;
        verifiedEvidenceCount[record.candidateId] -= 1;

        emit EvidenceReviewed(evidenceId, EvidenceStatus.Revoked, msg.sender, reasonURI);
    }

    function getEvidence(bytes32 evidenceId) external view returns (EvidenceRecord memory) {
        return _evidence(evidenceId);
    }

    function _evidence(bytes32 evidenceId) internal view returns (EvidenceRecord storage record) {
        record = evidenceRecords[evidenceId];
        if (record.status == EvidenceStatus.None) revert EvidenceNotFound();
    }
}
