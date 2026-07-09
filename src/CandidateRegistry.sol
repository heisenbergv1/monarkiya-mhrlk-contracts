// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {MhrlkAccess} from "./MhrlkAccess.sol";
import {ICandidateRegistry} from "../interfaces/ICandidateRegistry.sol";

/// @title CandidateRegistry
/// @notice Stores candidate identity anchors and candidate lifecycle status.
contract CandidateRegistry is MhrlkAccess, ICandidateRegistry {
    struct Candidate {
        bytes32 candidateId;
        bytes32 profileHash;
        string metadataURI;
        CandidateStatus status;
        bool criticalDisqualification;
        uint256 registeredAt;
        uint256 updatedAt;
    }

    mapping(bytes32 => Candidate) private candidates;

    event CandidateRegistered(
        bytes32 indexed candidateId,
        bytes32 indexed profileHash,
        string metadataURI,
        uint256 registeredAt
    );
    event CandidateProfileUpdated(bytes32 indexed candidateId, bytes32 indexed profileHash, string metadataURI);
    event CandidateDisqualificationSet(bytes32 indexed candidateId, bool criticalDisqualification, string reasonURI);
    event CandidateStatusChanged(bytes32 indexed candidateId, CandidateStatus status);

    error CandidateAlreadyExists();
    error CandidateNotFound();
    error InvalidHash();
    error InvalidStatus();

    function registerCandidate(bytes32 candidateId, bytes32 profileHash, string calldata metadataURI)
        external
        onlyProtocolAdmin
    {
        if (candidateId == bytes32(0) || profileHash == bytes32(0)) revert InvalidHash();
        if (candidates[candidateId].status != CandidateStatus.None) revert CandidateAlreadyExists();

        candidates[candidateId] = Candidate({
            candidateId: candidateId,
            profileHash: profileHash,
            metadataURI: metadataURI,
            status: CandidateStatus.Registered,
            criticalDisqualification: false,
            registeredAt: block.timestamp,
            updatedAt: block.timestamp
        });

        emit CandidateRegistered(candidateId, profileHash, metadataURI, block.timestamp);
    }

    function updateCandidateProfile(bytes32 candidateId, bytes32 profileHash, string calldata metadataURI)
        external
        onlyProtocolAdmin
    {
        Candidate storage candidate = _candidate(candidateId);
        if (profileHash == bytes32(0)) revert InvalidHash();

        candidate.profileHash = profileHash;
        candidate.metadataURI = metadataURI;
        candidate.updatedAt = block.timestamp;

        emit CandidateProfileUpdated(candidateId, profileHash, metadataURI);
    }

    function setCriticalDisqualification(bytes32 candidateId, bool value, string calldata reasonURI)
        external
        onlyProtocolAdmin
    {
        Candidate storage candidate = _candidate(candidateId);
        candidate.criticalDisqualification = value;
        candidate.updatedAt = block.timestamp;

        if (value) {
            candidate.status = CandidateStatus.Disqualified;
            emit CandidateStatusChanged(candidateId, CandidateStatus.Disqualified);
        } else if (candidate.status == CandidateStatus.Disqualified) {
            candidate.status = CandidateStatus.Registered;
            emit CandidateStatusChanged(candidateId, CandidateStatus.Registered);
        }

        emit CandidateDisqualificationSet(candidateId, value, reasonURI);
    }

    function setSelected(bytes32 candidateId) external onlyProtocolAdmin {
        Candidate storage candidate = _candidate(candidateId);
        if (candidate.criticalDisqualification) revert InvalidStatus();
        candidate.status = CandidateStatus.Selected;
        candidate.updatedAt = block.timestamp;
        emit CandidateStatusChanged(candidateId, CandidateStatus.Selected);
    }

    function setRemoved(bytes32 candidateId, string calldata reasonURI) external onlyProtocolAdmin {
        Candidate storage candidate = _candidate(candidateId);
        candidate.status = CandidateStatus.Removed;
        candidate.updatedAt = block.timestamp;
        emit CandidateStatusChanged(candidateId, CandidateStatus.Removed);
        emit CandidateDisqualificationSet(candidateId, true, reasonURI);
    }

    function getCandidate(bytes32 candidateId) external view returns (Candidate memory) {
        return _candidate(candidateId);
    }

    function candidateStatus(bytes32 candidateId) external view returns (CandidateStatus) {
        return candidates[candidateId].status;
    }

    function hasCriticalDisqualification(bytes32 candidateId) external view returns (bool) {
        return candidates[candidateId].criticalDisqualification;
    }

    function isCandidateActive(bytes32 candidateId) external view returns (bool) {
        CandidateStatus status = candidates[candidateId].status;
        return status == CandidateStatus.Registered || status == CandidateStatus.Selected;
    }

    function _candidate(bytes32 candidateId) internal view returns (Candidate storage candidate) {
        candidate = candidates[candidateId];
        if (candidate.status == CandidateStatus.None) revert CandidateNotFound();
    }
}
