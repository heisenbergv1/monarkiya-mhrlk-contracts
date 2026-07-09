# Security Model

## MVP Assumptions

This template assumes trusted protocol admins, verifiers, and score oracles.
That is acceptable for early MVP testing, but not for production.

## Roles

```txt
owner
  controls protocol admins

protocolAdmin
  manages candidates
  manages selection thresholds
  sets active rule version

verifier
  reviews evidence

scoreOracle
  submits score anchors
```

## Risks

### Admin Capture

If the admin key is compromised, candidate status and system thresholds may be manipulated.

Future fix:

```txt
multisig governance
timelock
on-chain proposal system
emergency pause
role separation
```

### Oracle Capture

If the score oracle is compromised, false scores may be submitted.

Future fix:

```txt
multiple score oracles
quorum-based score submission
challenge window
fraud proof process
score dispute process
```

### Evidence Fraud

Evidence hashes do not prove truth by themselves.
They only prove that a specific file or record existed.

Future fix:

```txt
verifier staking
reviewer reputation
public challenge period
source reputation scoring
external audit council
```

### Privacy Leakage

Never store raw sensitive documents on-chain.
Only store hashes, roots, and minimal statuses.

Future fix:

```txt
zero-knowledge proofs
private attestations
selective disclosure
verifiable credentials
```

## Production Requirements

Before real deployment:

```txt
complete threat model
professional audit
formal verification target list
100% branch-focused tests for critical paths
multisig ownership
no single-person admin power
clear upgrade policy
clear emergency removal process
```
