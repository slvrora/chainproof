ChainProof

A lightweight on-chain credential and reputation system built in Solidity.

Overview

ChainProof is an on-chain credential and reputation system that allows a trusted administrator to issue non-transferable credentials to community members. Each credential contributes to a user's trust score, which can then be used to gate access to privileged functionality.

The goal is to create a transparent, tamper-proof reputation layer where achievements remain permanently associated with the wallet that earned them.

---

Features

Credential Issuance

An administrator can issue credentials to any wallet address.

Each credential contains:

- Title
- Level (1 = Basic, 2 = Intermediate, 3 = Advanced)
- Timestamp of issuance

Every issuance is permanently recorded on-chain and emits an event for transparency.

---

Trust Score Calculation

Trust is derived from both:

1. The quality of credentials earned.
2. Consistent participation over time.

Each credential contributes the square of its level value:

Level| Contribution
Basic (1)| 1² = 1
Intermediate (2)| 2² = 4
Advanced (3)| 3² = 9

This ensures higher-level achievements have a significantly greater impact on reputation.

Formula

Trust Score = Σ(level²) + floor(number of credentials / 3) × 3

Consistency Bonus:

- Every 3 credentials earned grants an additional 3 trust points.
- This rewards sustained engagement while keeping credential quality as the primary factor.

Example:

- 1 Advanced credential → 9 points
- 2 Advanced credentials → 18 points
- 3 Advanced credentials → 27 + 3 bonus = 30 points

---

Access Gating

The contract uses a trust-based access mechanism.

The function:

"accessGranted()"

returns "true" only if the caller's trust score meets the required threshold.

Otherwise, the transaction reverts with:

"ChainProof: trust score below required threshold"

This demonstrates how reputation can be used for permissioned access.

---

Duplicate Credential Prevention

The same credential title cannot be issued twice to the same wallet.

Example:

- Alice → "Completed BlockBase" → Allowed
- Alice → "Completed BlockBase" → Rejected

Why?

A credential title represents a unique achievement.

Allowing duplicates would artificially inflate trust scores without requiring any additional contribution. Rejecting duplicates preserves the integrity of the reputation system.

---

Non-Transferability

Credentials are permanently bound to the wallet address that earned them.

This is achieved by:

- Storing credentials directly against wallet addresses.
- Not providing any transfer functionality.
- Not providing any approval or reassignment mechanism.

Because trust scores are calculated from credentials attached to a specific wallet, reputation cannot be bought, sold, or transferred.

Why It Matters

The value of a credential comes from proving that a specific wallet completed a specific achievement.

If credentials could be transferred, users could purchase reputation rather than earn it. Non-transferability prevents this and preserves trust in the system.

---

Smart Contract Design

Admin-Controlled Issuance

Only the contract administrator can issue credentials.

The admin address is stored as an immutable variable, meaning it is assigned once during deployment and cannot be changed afterward.

Events

The contract emits a "CredentialIssued" event whenever a credential is successfully issued.



B.Tech, Electrical and Electronics Engineering

IIT Guwahati
