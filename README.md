# monarkiya-mhrlk-contracts

Smart contract MVP for **Monarkiyang Maharlika**.

This repository contains the on-chain contracts that may later enforce the deterministic parts of the Monarkiya Maharlika protocol: candidate registration, evidence hashes, merit scores, eligibility checks, selection records, and audit events.

This is not the full political/legal system. The full rules, laws, formulas, and governance model should live in:

```txt
monarkiya-mhrlk-protocol
```

This repository only implements the parts that are clear, deterministic, and safe enough to place on-chain.

---

## Tech Stack

```txt
Solidity 0.8.24
Foundry
EVM-compatible chains
```

No external dependencies are required in this starter template.

---

## Repository Structure

```txt
monarkiya-mhrlk-contracts/
  src/
    MhrlkAccess.sol
    CandidateRegistry.sol
    EvidenceRegistry.sol
    MeritScoring.sol
    ImperialSelection.sol

  interfaces/
    ICandidateRegistry.sol
    IEvidenceRegistry.sol
    IMeritScoring.sol

  test/
    CandidateRegistry.t.sol
    EvidenceRegistry.t.sol
    MeritScoring.t.sol
    ImperialSelection.t.sol

  script/
    deploy-local.sh

  docs/
    contract-architecture.md
    security-model.md

  deployments/
    .gitkeep

  abi/
    .gitkeep

  audits/
    README.md

  foundry.toml
  package.json
```

---

## Quick Start

Install Foundry first:

```bash
curl -L https://foundry.paradigm.xyz | bash
foundryup
```

Run the project:

```bash
forge build
forge test
```

Run local chain:

```bash
anvil
```

Deploy locally in a second terminal:

```bash
bash script/deploy-local.sh
```

---

## MVP Contract Boundaries

Good for this repo:

```txt
candidate registration
evidence hash anchoring
verified evidence count
merit score anchoring
rule version hash
audit events
eligibility status
selection record
```

Not good for this repo yet:

```txt
human psychological interpretation
long-form moral reasoning
private evidence storage
raw personal documents
complex political judgment
scientific claims that still need human review
```

The rule is simple:

> Put hashes, statuses, thresholds, and deterministic checks on-chain. Keep sensitive evidence and human interpretation off-chain.

---

## Core MVP Flow

```txt
1. Candidate is registered.
2. Evidence is submitted as a hash.
3. Verifier marks evidence as verified or rejected.
4. Score oracle submits a score based on protocol rules.
5. ImperialSelection checks minimum score and disqualification status.
6. Candidate can be selected only if deterministic requirements pass.
```

---

## Important Security Note

This template is for MVP experimentation only.

Do not deploy to mainnet without:

```txt
professional audit
formal review
complete tests
threat model
role management review
upgrade strategy
emergency pause design
legal review
```
