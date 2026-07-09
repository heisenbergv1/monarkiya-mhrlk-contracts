// SPDX-License-Identifier: MIT
pragma solidity ^0.8.24;

import {CandidateRegistry} from "../src/CandidateRegistry.sol";
import {ICandidateRegistry} from "../interfaces/ICandidateRegistry.sol";

contract CandidateRegistryTest {
    function testRegisterCandidate() public {
        CandidateRegistry registry = new CandidateRegistry();
        bytes32 candidateId = keccak256("candidate:marcus");
        bytes32 profileHash = keccak256("profile:v1");

        registry.registerCandidate(candidateId, profileHash, "ipfs://candidate-profile");

        require(registry.isCandidateActive(candidateId), "candidate should be active");
        require(
            registry.candidateStatus(candidateId) == ICandidateRegistry.CandidateStatus.Registered,
            "candidate should be registered"
        );
    }

    function testCriticalDisqualificationMakesCandidateInactiveForSelection() public {
        CandidateRegistry registry = new CandidateRegistry();
        bytes32 candidateId = keccak256("candidate:marcus");
        bytes32 profileHash = keccak256("profile:v1");

        registry.registerCandidate(candidateId, profileHash, "ipfs://candidate-profile");
        registry.setCriticalDisqualification(candidateId, true, "ipfs://reason");

        require(registry.hasCriticalDisqualification(candidateId), "critical disqualification should be true");
        require(
            registry.candidateStatus(candidateId) == ICandidateRegistry.CandidateStatus.Disqualified,
            "candidate should be disqualified"
        );
    }
}
