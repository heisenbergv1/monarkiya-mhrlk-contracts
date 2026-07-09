# Contract Architecture

## Purpose

The contracts implement only the deterministic and auditable parts of the Monarkiyang Maharlika protocol.

The off-chain protocol repo defines the law, rules, formulas, scientific validation model, and governance process.
The contracts anchor selected outcomes on-chain.

## Contracts

### `CandidateRegistry.sol`

Stores candidate identity anchors and lifecycle status.

On-chain data:

```txt
candidateId
profileHash
metadataURI
status
criticalDisqualification
registeredAt
updatedAt
```

Raw personal data must stay off-chain.

### `EvidenceRegistry.sol`

Stores evidence hashes and review outcomes.

On-chain data:

```txt
evidenceId
candidateId
evidenceHash
evidenceURI
status
reviewer
submittedAt
reviewedAt
```

The evidence document itself should live in IPFS, Arweave, a database, or other off-chain storage.
The contract stores only the hash and status.

### `MeritScoring.sol`

Stores score anchors.

On-chain data:

```txt
candidateId
scoreBps
ruleVersionHash
evidenceRoot
mathProofHash
explanationURI
submittedBy
submittedAt
```

`scoreBps` means basis points:

```txt
10000 = 100.00%
8500  = 85.00%
```

### `ImperialSelection.sol`

Checks deterministic selection requirements:

```txt
candidate is active
candidate has no critical disqualification
candidate score >= minimum score
candidate has enough verified evidence
candidate score uses active rule version
```

If all checks pass, it calls `CandidateRegistry.setSelected`.

## MVP Flow

```txt
CandidateRegistry.registerCandidate
EvidenceRegistry.submitEvidence
EvidenceRegistry.reviewEvidence
MeritScoring.submitScore
ImperialSelection.canSelect
ImperialSelection.selectCandidate
```
