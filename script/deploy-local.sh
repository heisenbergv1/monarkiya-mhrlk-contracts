#!/usr/bin/env bash
set -euo pipefail

RPC_URL="${RPC_URL:-http://127.0.0.1:8545}"
PRIVATE_KEY="${PRIVATE_KEY:-}"

if [ -z "$PRIVATE_KEY" ]; then
  echo "PRIVATE_KEY is required. Copy .env.example to .env and export it, or pass PRIVATE_KEY inline."
  exit 1
fi

echo "Deploying CandidateRegistry..."
CANDIDATE_REGISTRY=$(forge create src/CandidateRegistry.sol:CandidateRegistry \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --json | jq -r '.deployedTo')

echo "CandidateRegistry: $CANDIDATE_REGISTRY"

echo "Deploying EvidenceRegistry..."
EVIDENCE_REGISTRY=$(forge create src/EvidenceRegistry.sol:EvidenceRegistry \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --constructor-args "$CANDIDATE_REGISTRY" \
  --json | jq -r '.deployedTo')

echo "EvidenceRegistry: $EVIDENCE_REGISTRY"

echo "Deploying MeritScoring..."
MERIT_SCORING=$(forge create src/MeritScoring.sol:MeritScoring \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --constructor-args "$CANDIDATE_REGISTRY" \
  --json | jq -r '.deployedTo')

echo "MeritScoring: $MERIT_SCORING"

echo "Deploying ImperialSelection..."
IMPERIAL_SELECTION=$(forge create src/ImperialSelection.sol:ImperialSelection \
  --rpc-url "$RPC_URL" \
  --private-key "$PRIVATE_KEY" \
  --constructor-args "$CANDIDATE_REGISTRY" "$EVIDENCE_REGISTRY" "$MERIT_SCORING" \
  --json | jq -r '.deployedTo')

echo "ImperialSelection: $IMPERIAL_SELECTION"

echo "Deployment complete."
