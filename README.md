# JungleDAO Governance

<!-- QuickPrompt Solutions CTA -->
<p align="center">
  <a href="https://quickprompt.solutions/plans?utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_pro"><img alt="Creator Pro $19/mo" src="https://img.shields.io/badge/Creator%20Pro-%2419%2Fmo-f4bc4f?style=for-the-badge"></a>
  <a href="https://quickprompt.solutions/plans?utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_team"><img alt="Team $79/mo" src="https://img.shields.io/badge/Team-%2479%2Fmo-0f0c29?style=for-the-badge"></a>
  <a href="https://quickprompt.solutions/go/api?utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_api"><img alt="Metered Governed API $0.25 per run" src="https://img.shields.io/badge/Metered%20API-%240.25%2Frun-2ea44f?style=for-the-badge"></a>
</p>

> **QuickPrompt Solutions**: [Creator Pro, $19/mo](https://buy.stripe.com/14A3cp7P5gZMaNW3IQ8IU0b?client_reference_id=src_gh_JungleDAO-Governance_pro&utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_pro) · [Team, $79/mo](https://buy.stripe.com/bJeaERd9pbFsg8g0wE8IU01?client_reference_id=src_gh_JungleDAO-Governance_team&utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_team) · [Metered Governed API, $0.25/run](https://quickprompt.solutions/go/api?utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_api) · [Public proof](https://quickprompt.solutions/proof?utm_source=github&utm_medium=readme&utm_campaign=JungleDAO-Governance&utm_content=readme_proof)

Core governance infrastructure for the JungleDAO ecosystem. This repository contains the Anchor-based programs responsible for proposal creation, stake-weighted voting, and trustless execution.

## Overview
The protocol uses a decentralized voting mechanism to manage treasury allocations and parameter adjustments. It is designed to be modular, allowing the DAO to evolve its voting logic without migrating the entire state.

### Key Features
* **Weighted Voting:** Voting power is determined by token/NFT snapshots.
* **Timelocked Execution:** Mandatory cooldown period between a successful vote and instruction execution to protect the community.
* **State Machine:** Proposals transition through `Active -> Passed/Failed -> Executed` to prevent double-spending or replay attacks.

## Getting Started

### Prerequisites
* [Rust](https://www.rust-lang.org/)
* [Solana CLI](https://docs.solana.com/cli/install-solana-cli-tools)
* [Anchor Framework](https://www.anchor-lang.com/)

### Build & Test
1.  **Install dependencies:**
    ```bash
    yarn install
    ```
2.  **Build the program:**
    ```bash
    anchor build
    ```
3.  **Run the local test suite:**
    ```bash
    anchor test
    ```

## Program Architecture
The main logic resides in `programs/jungle-dao-governance/src/lib.rs`. 
* `initialize`: Sets up governance parameters (quorum, delay).
* `vote`: Records user sentiment based on current stake.
* `execute`: Triggers the on-chain instruction once the timelock expires.

