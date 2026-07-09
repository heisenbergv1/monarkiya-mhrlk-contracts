// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CandidateRegistry} from "../src/CandidateRegistry.sol";
import {MeritScoring} from "../src/MeritScoring.sol";

contract MeritScoringTest {
    function testSubmitScore() public {
        CandidateRegistry candidateRegistry = new CandidateRegistry();
        MeritScoring meritScoring = new MeritScoring(address(candidateRegistry));

        bytes32 candidateId = keccak256("candidate:marcus");
        bytes32 ruleVersionHash = keccak256("rules:v1");
        bytes32 evidenceRoot = keccak256("evidence-root:v1");
        bytes32 mathProofHash = keccak256("math-proof:v1");

        candidateRegistry.registerCandidate(candidateId, keccak256("profile:v1"), "ipfs://candidate-profile");

        meritScoring.submitScore(
            candidateId,
            8_700,
            ruleVersionHash,
            evidenceRoot,
            mathProofHash,
            "ipfs://score-explanation"
        );

        require(meritScoring.latestScoreBps(candidateId) == 8_700, "score should be 8700 bps");
        require(meritScoring.latestRuleVersionHash(candidateId) == ruleVersionHash, "rule version mismatch");
        require(meritScoring.scoreHistoryLength(candidateId) == 1, "history length should be 1");
    }
}
