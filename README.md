# ChainProof

A lightweight on-chain credential and reputation system built in Solidity.

## Overview

ChainProof allows a trusted administrator to issue non-transferable credentials to community members. Credentials contribute to a trust score that can be used to gate access to privileged actions.

## Features

- Admin-only credential issuance
- Trust score calculation based on credential level
- Consistency bonus for sustained participation
- Duplicate credential prevention
- Non-transferable credentials
- Trust-based access control
- Event emission for transparency

## Trust Score Formula

Each credential contributes the square of its level value:

- Basic (Level 1) → 1 point
- Intermediate (Level 2) → 4 points
- Advanced (Level 3) → 9 points

Consistency Bonus:

- +3 points for every 3 credentials earned

Trust Score:

```text
score = Σ(level²) + floor(credentials / 3) × 3
```

## Non-Transferability

Credentials are permanently linked to the wallet that earned them. The contract does not provide any transfer, approval, or reassignment functionality, ensuring that reputation cannot be bought or transferred.

## Access Control

The `accessGranted()` function allows access only when the caller's trust score meets the required threshold. Otherwise, the transaction reverts with an appropriate error message.

## Repository Contents

- `ChainProof.sol` – Smart contract source code
- `Successful_Transaction.jpeg` – Successful access check
- `Failed_Transaction.jpeg` – Failed access check with revert message

## Tech Stack

- Solidity
- Remix IDE
- Ethereum Virtual Machine (EVM)

## Author

Varad Fadte  
B.Tech, Electrical and Electronics Engineering  
IIT Guwahati
