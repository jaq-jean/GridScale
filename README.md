# GridScale

A comprehensive smart contract for managing energy infrastructure investments through tokenization on the Stacks blockchain. GridScale enables decentralized funding and management of smart grid projects, battery storage facilities, and transmission infrastructure upgrades.

## Overview

GridScale implements a SIP-010 compliant fungible token that represents ownership stakes in energy infrastructure projects. The platform facilitates transparent investment tracking, project management, and reward distribution for renewable energy infrastructure development.

## Features

- **SIP-010 Compliant Token**: Fully compatible with the Stacks token standard
- **Project Tokenization**: Convert energy infrastructure projects into investable token-based assets
- **Multi-Project Support**: Manages three types of infrastructure projects:
  - Smart Grid Deployment
  - Battery Storage Facilities
  - Transmission Modernization
- **Investment Tracking**: Complete tracking of investor contributions and project portfolios
- **Progress Monitoring**: Track project completion percentages and funding status
- **Reward Distribution**: Automated reward system for project investors
- **Decentralized Governance**: Owner-managed project registration and status control

## Technical Specifications

### Blockchain Platform
- **Blockchain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 2
- **Epoch**: 2.5
- **Token Standard**: SIP-010

### Token Details
- **Token Name**: GridScale Token
- **Token Symbol**: GRID
- **Decimals**: 6
- **Token Unit**: 1 GRID = 1,000,000 micro-units

### Contract Architecture

#### Data Structures

**Projects Map**
```clarity
{
    name: string-ascii(100),
    project-type: uint,
    description: string-utf8(500),
    owner: principal,
    target-funding: uint,
    current-funding: uint,
    capacity-mw: uint,
    location: string-ascii(100),
    is-active: bool,
    completion-percentage: uint,
    created-at: uint
}
```

**Investment Tracking**
```clarity
{
    amount: uint,
    timestamp: uint
}
```

#### Project Types
- `PROJECT-TYPE-SMART-GRID` (1): Smart grid deployment projects
- `PROJECT-TYPE-BATTERY-STORAGE` (2): Battery storage facilities
- `PROJECT-TYPE-TRANSMISSION` (3): Transmission infrastructure modernization

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) >= 1.0.0
- [Node.js](https://nodejs.org/) >= 16.0.0
- [Stacks Wallet](https://www.hiro.so/wallet)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd GridScale
```

2. Navigate to the contract directory:
```bash
cd GridScale_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract:
```bash
clarinet check
```

5. Run tests:
```bash
clarinet test
```

## Usage Examples

### Initialize the Contract

```clarity
;; Initialize with 1,000,000 GRID tokens (1,000,000,000,000 micro-units)
(contract-call? .GridScale initialize u1000000000000)
```

### Register a New Project

```clarity
;; Register a smart grid project
(contract-call? .GridScale register-project
    "Downtown Smart Grid"
    u1  ;; Smart Grid type
    u"Advanced smart grid deployment for downtown district with IoT sensors"
    u500000000000  ;; Target funding: 500,000 GRID
    u50  ;; Capacity: 50 MW
    "New York, NY"
)
```

### Invest in a Project

```clarity
;; Invest 10,000 GRID tokens in project #1
(contract-call? .GridScale invest-in-project u1 u10000000000)
```

### Transfer Tokens

```clarity
;; Transfer 100 GRID tokens to another address
(contract-call? .GridScale transfer
    u100000000  ;; 100 GRID
    tx-sender
    'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7
    none
)
```

### Update Project Progress

```clarity
;; Update project completion to 75%
(contract-call? .GridScale update-project-progress u1 u75)
```

### Query Functions

```clarity
;; Get project details
(contract-call? .GridScale get-project u1)

;; Get investor's token balance
(contract-call? .GridScale get-balance 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)

;; Get funding progress percentage
(contract-call? .GridScale get-funding-progress u1)

;; Check if project is fully funded
(contract-call? .GridScale is-project-fully-funded u1)

;; Get investor's project portfolio
(contract-call? .GridScale get-investor-projects tx-sender)
```

## Contract Functions Documentation

### Administrative Functions

#### `initialize`
Initializes the contract with an initial token supply.
- **Parameters**: `initial-supply` (uint)
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

#### `mint`
Mints new GRID tokens to a specified recipient.
- **Parameters**: `amount` (uint), `recipient` (principal)
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

### Project Management Functions

#### `register-project`
Registers a new energy infrastructure project.
- **Parameters**:
  - `name` (string-ascii 100): Project name
  - `project-type` (uint): Type of project (1=Smart Grid, 2=Battery Storage, 3=Transmission)
  - `description` (string-utf8 500): Project description
  - `target-funding` (uint): Funding goal in GRID tokens
  - `capacity-mw` (uint): Project capacity in megawatts
  - `location` (string-ascii 100): Project location
- **Authorization**: Contract owner only
- **Returns**: `(response uint uint)` - Returns project ID

#### `invest-in-project`
Invests GRID tokens in a registered project.
- **Parameters**: `project-id` (uint), `amount` (uint)
- **Authorization**: Any token holder
- **Returns**: `(response bool uint)`

#### `update-project-progress`
Updates the completion percentage of a project.
- **Parameters**: `project-id` (uint), `completion-percentage` (uint)
- **Authorization**: Contract owner or project owner
- **Returns**: `(response bool uint)`

#### `toggle-project-status`
Activates or deactivates a project.
- **Parameters**: `project-id` (uint)
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

#### `distribute-rewards`
Distributes rewards to project investors.
- **Parameters**: `project-id` (uint), `investor` (principal), `reward-amount` (uint)
- **Authorization**: Contract owner only
- **Returns**: `(response bool uint)`

### Token Functions (SIP-010)

#### `transfer`
Transfers GRID tokens between addresses.
- **Parameters**: `amount` (uint), `sender` (principal), `recipient` (principal), `memo` (optional buff)
- **Authorization**: Sender must be tx-sender
- **Returns**: `(response bool uint)`

### Read-Only Functions

#### `get-name`
Returns the token name.
- **Returns**: `(response string-ascii uint)`

#### `get-symbol`
Returns the token symbol.
- **Returns**: `(response string-ascii uint)`

#### `get-decimals`
Returns the number of decimals (6).
- **Returns**: `(response uint uint)`

#### `get-balance`
Returns the token balance of an account.
- **Parameters**: `account` (principal)
- **Returns**: `(response uint uint)`

#### `get-total-supply`
Returns the total token supply.
- **Returns**: `(response uint uint)`

#### `get-project`
Returns complete project information.
- **Parameters**: `project-id` (uint)
- **Returns**: `(response (optional project-data) uint)`

#### `get-investment`
Returns investment details for a specific investor and project.
- **Parameters**: `project-id` (uint), `investor` (principal)
- **Returns**: `(response (optional investment-data) uint)`

#### `get-investor-projects`
Returns list of project IDs an investor has invested in.
- **Parameters**: `investor` (principal)
- **Returns**: `(response (optional (list 100 uint)) uint)`

#### `get-funding-progress`
Returns the funding progress percentage for a project.
- **Parameters**: `project-id` (uint)
- **Returns**: `(response uint uint)`

#### `get-project-count`
Returns the total number of registered projects.
- **Returns**: `(response uint uint)`

#### `get-project-type-name`
Returns the human-readable name of a project type.
- **Parameters**: `project-type` (uint)
- **Returns**: `(response string-ascii uint)`

#### `is-project-fully-funded`
Checks if a project has reached its funding goal.
- **Parameters**: `project-id` (uint)
- **Returns**: `(response bool uint)`

## Deployment Guide

### Local Development (Devnet)

1. Start Clarinet console:
```bash
clarinet console
```

2. Initialize the contract:
```clarity
(contract-call? .GridScale initialize u1000000000000)
```

### Testnet Deployment

1. Configure your testnet settings in `settings/Testnet.toml`

2. Deploy to testnet:
```bash
clarinet deployments apply -p deployments/default.devnet-plan.yaml
```

3. Verify deployment:
```bash
clarinet deployments check
```

### Mainnet Deployment

1. Update mainnet configuration in `settings/Mainnet.toml`

2. Thoroughly test on testnet before mainnet deployment

3. Deploy to mainnet:
```bash
clarinet deployments apply -p deployments/mainnet-plan.yaml --mainnet
```

4. Verify contract on Stacks Explorer

## Security Notes

### Access Controls
- **Contract Owner**: Has exclusive rights to initialize, mint tokens, register projects, toggle project status, and distribute rewards
- **Project Owners**: Can update progress on their own projects
- **Token Holders**: Can transfer tokens and invest in active projects

### Important Considerations

1. **Initialization**: The contract can only be initialized once. Ensure the initial supply is correct before deployment.

2. **Token Decimals**: All amounts must account for 6 decimals (1 GRID = 1,000,000 micro-units).

3. **Investment Security**: Tokens are immediately transferred to project owners upon investment. Ensure proper vetting of projects before registration.

4. **Project Validation**: Only three project types are valid (1, 2, 3). Invalid types will be rejected.

5. **Funding Tracking**: The contract tracks funding but does not enforce funding caps. Projects can receive funding beyond their target.

6. **Completion Percentage**: Must be between 0-100. No validation on truthfulness of reported progress.

7. **No Token Burn**: The contract does not implement a burn function. Total supply only increases.

8. **Investment History**: Each investor can invest multiple times in the same project. The investment map stores only the most recent investment amount.

### Best Practices

- Conduct thorough audits before mainnet deployment
- Implement off-chain project verification before registration
- Monitor project progress and funding regularly
- Use multi-signature wallets for contract owner operations
- Implement additional governance mechanisms for production use
- Consider time-locks for critical operations
- Verify project owners' identities and capabilities
- Establish clear reward distribution criteria

### Known Limitations

- Maximum 100 projects per investor portfolio
- Project iteration functions are placeholders (e.g., `get-total-capacity`)
- No automatic fund release mechanism based on milestones
- No dispute resolution mechanism
- Investment tracking overwrites previous investments by same investor in same project

## Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| 100 | ERR-NOT-AUTHORIZED | Caller not authorized for this operation |
| 101 | ERR-INSUFFICIENT-BALANCE | Insufficient token balance |
| 102 | ERR-INVALID-AMOUNT | Invalid amount provided |
| 103 | ERR-PROJECT-NOT-FOUND | Project does not exist |
| 104 | ERR-PROJECT-ALREADY-EXISTS | Project already registered |
| 105 | ERR-PROJECT-NOT-ACTIVE | Project is not active |
| 106 | ERR-INSUFFICIENT-FUNDING | Insufficient funding available |
| 107 | ERR-ALREADY-INVESTED | Already invested in project |
| 108 | ERR-TRANSFER-FAILED | Token transfer failed |

## License

This project is provided as-is for energy infrastructure tokenization purposes.

## Contributing

Contributions are welcome. Please ensure all tests pass and follow Clarity best practices.

## Support

For issues, questions, or contributions, please open an issue in the repository.

---

**Disclaimer**: This smart contract is provided for educational and development purposes. Conduct thorough security audits and testing before deploying to production environments. Energy infrastructure investments carry risks and should be properly regulated and vetted.
