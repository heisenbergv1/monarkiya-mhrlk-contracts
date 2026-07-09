// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CandidateRegistry} from "../src/CandidateRegistry.sol";
import {EvidenceRegistry} from "../src/EvidenceRegistry.sol";
import {MeritScoring} from "../src/MeritScoring.sol";
import {ImperialSelection} from "../src/ImperialSelection.sol";
import {ICandidateRegistry} from "../interfaces/ICandidateRegistry.sol";

contract ImperialSelectionTest {
    function testSelectCandidate() public {
        CandidateRegistry candidateRegistry = new CandidateRegistry();
        EvidenceRegistry evidenceRegistry = new EvidenceRegistry(address(candidateRegistry));
        MeritScoring meritScoring = new MeritScoring(address(candidateRegistry));
        ImperialSelection selection =
            new ImperialSelection(address(candidateRegistry), address(evidenceRegistry), address(meritScoring));

        candidateRegistry.setProtocolAdmin(address(selection), true);

        bytes32 candidateId = keccak256("candidate:marcus");
        bytes32 ruleVersionHash = keccak256("rules:v1");
        bytes32 evidenceRoot = keccak256("evidence-root:v1");
        bytes32 mathProofHash = keccak256("math-proof:v1");

        candidateRegistry.registerCandidate(candidateId, keccak256("profile:v1"), "ipfs://candidate-profile");

        bytes32 evidenceId = evidenceRegistry.submitEvidence(candidateId, keccak256("evidence:v1"), "ipfs://evidence");
        evidenceRegistry.reviewEvidence(evidenceId, EvidenceRegistry.EvidenceStatus.Verified, "ipfs://review");

        meritScoring.submitScore(
            candidateId,
            8_700,
            ruleVersionHash,
            evidenceRoot,
            mathProofHash,
            "ipfs://score-explanation"
        );

        selection.setActiveRuleVersionHash(ruleVersionHash);
        require(selection.canSelect(candidateId), "candidate should be selectable");

        selection.selectCandidate(candidateId);

        require(
            candidateRegistry.candidateStatus(candidateId) == ICandidateRegistry.CandidateStatus.Selected,
            "candidate should be selected"
        );
    }
}
