// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CandidateRegistry} from "../src/CandidateRegistry.sol";
import {EvidenceRegistry} from "../src/EvidenceRegistry.sol";

contract EvidenceRegistryTest {
    function testSubmitAndVerifyEvidence() public {
        CandidateRegistry candidateRegistry = new CandidateRegistry();
        EvidenceRegistry evidenceRegistry = new EvidenceRegistry(address(candidateRegistry));

        bytes32 candidateId = keccak256("candidate:marcus");
        candidateRegistry.registerCandidate(candidateId, keccak256("profile:v1"), "ipfs://candidate-profile");

        bytes32 evidenceId = evidenceRegistry.submitEvidence(candidateId, keccak256("evidence:v1"), "ipfs://evidence");
        evidenceRegistry.reviewEvidence(evidenceId, EvidenceRegistry.EvidenceStatus.Verified, "ipfs://review");

        require(evidenceRegistry.verifiedEvidenceCount(candidateId) == 1, "verified evidence count should be 1");
    }
}
