# HealthGuard

A comprehensive smart contract system for managing healthcare resilience pools that tokenize pandemic preparedness infrastructure, biodefense capabilities, and medical supply chain robustness on the Stacks blockchain.

## Overview

HealthGuard provides a decentralized platform for coordinating and incentivizing healthcare resilience through tokenized staking pools. The system enables stakeholders to invest in critical healthcare infrastructure, track biodefense capabilities, and monitor supply chain metrics, creating a transparent and accountable framework for pandemic preparedness.

## Features

### Resilience Pool Management
- Create and manage multiple resilience pools for different healthcare categories
- Support for three primary pool types: pandemic preparedness, biodefense, and supply chain
- Risk scoring system (0-100 scale) for pool assessment
- Flexible pool activation and deactivation controls
- Real-time tracking of total staked amounts and participant counts

### Tokenized Staking System
- SIP-010 compliant fungible token (healthguard-token)
- Minimum stake requirement of 1,000 tokens for pool participation
- Stake and unstake functionality with automatic token minting/burning
- Individual stake tracking with rewards accounting
- Balance and supply queries for transparency

### Infrastructure Asset Tracking
- Register and manage healthcare infrastructure assets
- Support for multiple asset types: hospitals, laboratories, supply depots, research facilities
- Location-based asset tracking
- Capacity and valuation metrics
- Operational status monitoring with audit timestamps

### Biodefense Capability Registry
- Comprehensive biodefense capability tracking system
- Four primary categories: vaccine production, diagnostics, treatment, surveillance
- Capacity measurement in standardized units
- Five-level readiness scale (1-5) for capability assessment
- Pool-linked capability management

### Supply Chain Metrics
- Real-time supply chain performance monitoring
- Supplier diversity tracking
- Redundancy level assessment (percentage-based)
- Average delivery time measurement (in blocks)
- Reliability scoring (0-100 scale)

### Access Control and Authorization
- Contract owner privileges for critical operations
- Pool-specific manager authorization system
- Granular permission management for infrastructure and capability updates
- Emergency contract pause functionality

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Token Standard**: SIP-010 Fungible Token
- **Contract Version**: 1.0.0

### Constants and Parameters
- **Minimum Stake**: 1,000,000,000 micro-tokens (1,000 tokens)
- **Risk Score Range**: 0-100
- **Readiness Level Range**: 1-5
- **Percentage Metrics Range**: 0-100

### Error Codes
- `u100`: Owner-only operation
- `u101`: Not authorized
- `u102`: Insufficient balance
- `u103`: Invalid amount
- `u104`: Pool not found
- `u105`: Infrastructure not found
- `u106`: Already exists
- `u107`: Pool inactive
- `u108`: Minimum stake not met

## Installation

### Prerequisites
- [Clarinet](https://github.com/hirosystems/clarinet) v2.0.0 or higher
- [Node.js](https://nodejs.org/) v18.0.0 or higher
- [npm](https://www.npmjs.com/) or [yarn](https://yarnpkg.com/)

### Setup Instructions

1. Clone the repository:
```bash
git clone <repository-url>
cd HealthGuard
```

2. Install dependencies:
```bash
cd HealthGuard_contract
npm install
```

3. Run tests:
```bash
npm test
```

4. Run tests with coverage:
```bash
npm run test:report
```

5. Watch mode for development:
```bash
npm run test:watch
```

## Usage Examples

### Creating a Resilience Pool

```clarity
(contract-call? .HealthGuard create-resilience-pool
    "Pandemic Response Pool"
    "pandemic-prep"
    u25)  ;; risk score of 25
```

### Staking in a Pool

```clarity
(contract-call? .HealthGuard stake-in-pool
    u1  ;; pool-id
    u5000000000)  ;; 5,000 tokens
```

### Adding Infrastructure Asset

```clarity
(contract-call? .HealthGuard add-infrastructure-asset
    "Central Hospital Emergency Wing"
    "hospital"
    "New York, NY"
    u500  ;; capacity
    u1    ;; pool-id
    u10000000)  ;; valuation
```

### Registering Biodefense Capability

```clarity
(contract-call? .HealthGuard register-biodefense-capability
    "mRNA Vaccine Production Line"
    "vaccine-prod"
    u1  ;; pool-id
    u1000000  ;; capacity units
    u4)  ;; readiness level
```

### Updating Supply Chain Metrics

```clarity
(contract-call? .HealthGuard update-supply-chain-metrics
    u1  ;; pool-id
    u25  ;; total suppliers
    u80  ;; redundancy level (80%)
    u144  ;; avg delivery time (144 blocks)
    u92)  ;; reliability score
```

### Querying Pool Information

```clarity
(contract-call? .HealthGuard get-pool-info u1)
```

### Checking User Stake

```clarity
(contract-call? .HealthGuard get-user-stake <principal> u1)
```

## Contract Functions Documentation

### Public Functions

#### create-resilience-pool
Creates a new resilience pool for healthcare infrastructure management.
- **Parameters**:
  - `name` (string-ascii 50): Pool name
  - `pool-type` (string-ascii 30): Type of pool ("pandemic-prep", "biodefense", "supply-chain")
  - `risk-score` (uint): Risk assessment score (0-100)
- **Returns**: `(response uint uint)` - New pool ID on success
- **Authorization**: Contract owner only

#### stake-in-pool
Stakes tokens in a specific resilience pool.
- **Parameters**:
  - `pool-id` (uint): Target pool identifier
  - `amount` (uint): Amount to stake (minimum 1,000 tokens)
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Any user (requires active pool and sufficient balance)

#### unstake-from-pool
Withdraws staked tokens from a resilience pool.
- **Parameters**:
  - `pool-id` (uint): Target pool identifier
  - `amount` (uint): Amount to unstake
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Any user with sufficient stake

#### add-infrastructure-asset
Registers a new healthcare infrastructure asset.
- **Parameters**:
  - `name` (string-ascii 100): Asset name
  - `asset-type` (string-ascii 30): Type ("hospital", "lab", "depot", "research-facility")
  - `location` (string-ascii 50): Geographic location
  - `capacity` (uint): Capacity metric
  - `pool-id` (uint): Associated pool
  - `valuation` (uint): Asset valuation
- **Returns**: `(response uint uint)` - New asset ID on success
- **Authorization**: Pool manager or contract owner

#### register-biodefense-capability
Registers a biodefense capability in the system.
- **Parameters**:
  - `name` (string-ascii 100): Capability name
  - `category` (string-ascii 30): Category ("vaccine-prod", "diagnostic", "treatment", "surveillance")
  - `pool-id` (uint): Associated pool
  - `capacity-units` (uint): Capacity measurement
  - `readiness-level` (uint): Readiness level (1-5)
- **Returns**: `(response uint uint)` - New capability ID on success
- **Authorization**: Pool manager or contract owner

#### update-supply-chain-metrics
Updates supply chain performance metrics for a pool.
- **Parameters**:
  - `pool-id` (uint): Target pool identifier
  - `total-suppliers` (uint): Number of suppliers
  - `redundancy-level` (uint): Redundancy percentage (0-100)
  - `avg-delivery-time` (uint): Average delivery time in blocks
  - `reliability-score` (uint): Reliability score (0-100)
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Pool manager or contract owner

#### authorize-pool-manager
Grants manager authorization for a specific pool.
- **Parameters**:
  - `manager` (principal): Manager address
  - `pool-id` (uint): Pool identifier
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Contract owner only

#### revoke-pool-manager
Revokes manager authorization for a specific pool.
- **Parameters**:
  - `manager` (principal): Manager address
  - `pool-id` (uint): Pool identifier
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Contract owner only

#### update-infrastructure-status
Updates the operational status of an infrastructure asset.
- **Parameters**:
  - `asset-id` (uint): Asset identifier
  - `operational` (bool): Operational status
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Pool manager or contract owner

#### set-contract-paused
Pauses or unpauses the entire contract.
- **Parameters**:
  - `paused` (bool): Pause status
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Contract owner only

#### set-pool-active
Activates or deactivates a specific pool.
- **Parameters**:
  - `pool-id` (uint): Pool identifier
  - `active` (bool): Active status
- **Returns**: `(response bool uint)` - Success boolean
- **Authorization**: Contract owner only

### Read-Only Functions

#### get-pool-info
Retrieves complete information about a resilience pool.
- **Parameters**: `pool-id` (uint)
- **Returns**: Optional pool data map

#### get-user-stake
Retrieves user's stake information for a specific pool.
- **Parameters**: `user` (principal), `pool-id` (uint)
- **Returns**: Optional stake data map

#### get-infrastructure-asset
Retrieves details of an infrastructure asset.
- **Parameters**: `asset-id` (uint)
- **Returns**: Optional asset data map

#### get-biodefense-capability
Retrieves biodefense capability information.
- **Parameters**: `capability-id` (uint)
- **Returns**: Optional capability data map

#### get-supply-chain-metrics
Retrieves supply chain metrics for a pool.
- **Parameters**: `pool-id` (uint)
- **Returns**: Optional metrics data map

#### get-total-pools
Returns the total number of pools created.
- **Returns**: `(response uint uint)`

#### get-total-infrastructure-assets
Returns the total number of infrastructure assets registered.
- **Returns**: `(response uint uint)`

#### is-contract-paused
Checks if the contract is currently paused.
- **Returns**: `(response bool uint)`

#### get-balance
Retrieves token balance for a user.
- **Parameters**: `user` (principal)
- **Returns**: `(response uint uint)`

#### get-total-supply
Returns the total supply of HealthGuard tokens.
- **Returns**: `(response uint uint)`

#### get-contract-owner
Returns the contract owner address.
- **Returns**: `(response principal uint)`

## Deployment Guide

### Local Deployment (Clarinet)

1. Navigate to the contract directory:
```bash
cd HealthGuard_contract
```

2. Check contract syntax:
```bash
clarinet check
```

3. Run in console mode:
```bash
clarinet console
```

4. Deploy to local devnet:
```bash
clarinet integrate
```

### Testnet Deployment

1. Configure your Clarinet.toml with testnet settings:
```toml
[network]
name = "testnet"
```

2. Deploy using Clarinet:
```bash
clarinet deploy --testnet
```

3. Verify deployment:
```bash
clarinet contracts list --testnet
```

### Mainnet Deployment

1. Audit the contract thoroughly before mainnet deployment
2. Configure Clarinet.toml for mainnet
3. Deploy with appropriate security measures:
```bash
clarinet deploy --mainnet
```

## Security Notes

### Access Control
- The contract implements a two-tier authorization system with contract owner and pool managers
- Critical functions like pool creation and manager authorization are restricted to the contract owner
- Pool-specific operations can be delegated to authorized managers

### Staking Security
- Minimum stake requirement (1,000 tokens) prevents dust attacks
- Tokens are minted on stake and burned on unstake, maintaining supply integrity
- Stake amounts are tracked per user per pool for accurate accounting

### Emergency Controls
- Contract pause functionality allows immediate halt of staking operations
- Pool-level activation controls provide granular operational management
- Audit timestamps on infrastructure assets ensure accountability

### Validation Safeguards
- Risk scores validated within 0-100 range
- Readiness levels validated within 1-5 range
- Percentage metrics validated within 0-100 range
- Amount validations prevent zero-value transactions

### Best Practices
- Always verify pool existence before staking
- Confirm authorization before attempting privileged operations
- Monitor contract pause status before transactions
- Maintain off-chain backups of critical asset and capability data
- Implement multi-signature schemes for contract owner operations in production
- Regular audits of infrastructure operational status recommended
- Conduct thorough testing on testnet before mainnet deployment

### Known Limitations
- The contract does not implement automated reward distribution mechanisms
- Supply chain metrics rely on authorized managers for updates
- No built-in dispute resolution mechanism for asset valuations
- Infrastructure asset capacity metrics are self-reported

## Contributing

Contributions to improve the HealthGuard smart contract system are welcome. Please ensure all code changes include appropriate test coverage.

## License

ISC

## Support

For issues, questions, or contributions, please refer to the project repository.
