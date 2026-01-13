# CohortVault

Demographic-indexed synthetic protocol tracking population aging, generational wealth transfers, and age cohort economic patterns through tokenized exposure.

## Overview

CohortVault is a Clarity smart contract deployed on the Stacks blockchain that enables tokenized exposure to age cohort economic patterns. The protocol tracks generational wealth distribution, demographic shifts, and intergenerational wealth transfers across five major age cohorts: Gen Z, Millennials, Gen X, Baby Boomers, and the Silent Generation.

By tokenizing exposure to cohort-specific economic metrics, CohortVault creates a synthetic tracking mechanism for demographic and wealth patterns that can be used for economic analysis, prediction markets, or hedging demographic risks.

## Features

- **Age Cohort Management**: Create and manage five distinct generational cohorts with demographic data
- **Tokenized Exposure**: Mint fungible tokens representing shares in specific age cohort performance
- **Wealth Tracking**: Record and update total wealth and per-capita wealth metrics for each cohort
- **Intergenerational Transfer Recording**: Track wealth transfers between cohorts (inheritance, gifts, etc.)
- **Performance Metrics**: Historical tracking of wealth growth and population changes per cohort
- **Position Management**: Users can invest in and withdraw from cohort positions
- **Token Transfers**: Full SIP-010 compliant fungible token functionality
- **Emergency Controls**: Protocol pause mechanism and cohort deactivation capabilities

## Technical Specifications

### Blockchain Platform
- **Chain**: Stacks
- **Language**: Clarity
- **Clarity Version**: 3
- **Token Standard**: SIP-010 Fungible Token

### Predefined Cohorts

| Cohort ID | Name | Birth Years | Age Range (2024) |
|-----------|------|-------------|------------------|
| 1 | Gen Z | 1997-2012 | 12-27 |
| 2 | Millennials | 1981-1996 | 28-43 |
| 3 | Gen X | 1965-1980 | 44-59 |
| 4 | Baby Boomers | 1946-1964 | 60-78 |
| 5 | Silent Generation | 1928-1945 | 79+ |

### Data Structures

**Cohorts Map**
- Stores cohort metadata including birth year ranges, population size, total wealth, wealth per capita, and active status

**User Positions Map**
- Tracks individual user investments in specific cohorts with share count, entry wealth index, and total invested amounts

**Wealth Transfers Map**
- Records wealth transfer history between cohort pairs

**Cohort Metrics Map**
- Stores historical performance data including wealth growth and population changes per time period

### Error Codes

| Code | Constant | Description |
|------|----------|-------------|
| u100 | err-owner-only | Function restricted to contract owner |
| u101 | err-not-found | Cohort or position not found |
| u102 | err-insufficient-balance | Insufficient token balance |
| u103 | err-invalid-cohort | Cohort ID invalid or inactive |
| u104 | err-invalid-amount | Amount must be greater than zero |
| u105 | err-cohort-exists | Cohort ID already exists |
| u106 | err-unauthorized | Unauthorized action or protocol paused |
| u107 | err-transfer-failed | Token transfer failed |

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or later
- [Node.js](https://nodejs.org/) v16 or later (for testing)
- [Stacks CLI](https://docs.stacks.co/docs/command-line-interface) (optional, for deployment)

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd CohortVault
```

2. Navigate to the contract directory:
```bash
cd CohortVault_contract
```

3. Install dependencies:
```bash
npm install
```

4. Verify the contract compiles:
```bash
clarinet check
```

5. Run the Clarinet console:
```bash
clarinet console
```

## Usage Examples

### Creating a Cohort (Owner Only)

```clarity
(contract-call? .CohortVault create-cohort
    u1
    "Gen Z"
    u1997
    u2012
    u67000000)
```

### Investing in a Cohort

```clarity
;; User invests 1000 tokens in Millennial cohort
(contract-call? .CohortVault invest-in-cohort u2 u1000)
```

### Updating Cohort Wealth (Owner Only)

```clarity
;; Update Gen X total wealth to 35 trillion (in smallest units)
(contract-call? .CohortVault update-cohort-wealth u3 u35000000000000)
```

### Recording Wealth Transfer (Owner Only)

```clarity
;; Record 5 trillion wealth transfer from Boomers to Millennials
(contract-call? .CohortVault record-wealth-transfer u4 u2 u5000000000000)
```

### Withdrawing from Position

```clarity
;; Withdraw 500 tokens from Gen X position
(contract-call? .CohortVault withdraw-from-cohort u3 u500)
```

### Querying Cohort Information

```clarity
;; Get cohort data
(contract-call? .CohortVault get-cohort u2)

;; Get user position
(contract-call? .CohortVault get-user-position 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u2)

;; Calculate position value
(contract-call? .CohortVault calculate-position-value 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7 u2)

;; Get protocol status
(contract-call? .CohortVault get-protocol-status)
```

### Recording Performance Metrics (Owner Only)

```clarity
;; Record Q4 2024 metrics for Millennials: 5% wealth growth, 1% population change
(contract-call? .CohortVault record-cohort-metrics u2 u202404 5 1)
```

## Contract Functions Documentation

### Public Functions

#### create-cohort
```clarity
(define-public (create-cohort (cohort-id uint) (name (string-ascii 50))
                              (birth-year-start uint) (birth-year-end uint)
                              (population-size uint)))
```
**Owner only.** Initializes a new age cohort with demographic parameters.

**Parameters:**
- `cohort-id`: Unique identifier for the cohort
- `name`: Human-readable cohort name
- `birth-year-start`: Starting birth year for cohort range
- `birth-year-end`: Ending birth year for cohort range
- `population-size`: Initial population count

**Returns:** `(ok cohort-id)` on success

---

#### update-cohort-wealth
```clarity
(define-public (update-cohort-wealth (cohort-id uint) (new-wealth uint)))
```
**Owner only.** Updates the total wealth for a cohort and recalculates wealth per capita.

**Parameters:**
- `cohort-id`: Cohort to update
- `new-wealth`: New total wealth value

**Returns:** `(ok new-wealth)` on success

---

#### invest-in-cohort
```clarity
(define-public (invest-in-cohort (cohort-id uint) (amount uint)))
```
Allows users to invest in a cohort by minting cohort tokens.

**Parameters:**
- `cohort-id`: Target cohort
- `amount`: Number of tokens to mint

**Returns:** `(ok amount)` on success

---

#### withdraw-from-cohort
```clarity
(define-public (withdraw-from-cohort (cohort-id uint) (amount uint)))
```
Allows users to withdraw from a cohort position by burning tokens.

**Parameters:**
- `cohort-id`: Cohort to withdraw from
- `amount`: Number of tokens to burn

**Returns:** `(ok amount)` on success

---

#### record-wealth-transfer
```clarity
(define-public (record-wealth-transfer (from-cohort uint) (to-cohort uint) (amount uint)))
```
**Owner only.** Records wealth transfer between cohorts and updates their respective wealth totals.

**Parameters:**
- `from-cohort`: Source cohort
- `to-cohort`: Destination cohort
- `amount`: Wealth amount transferred

**Returns:** `(ok amount)` on success

---

#### record-cohort-metrics
```clarity
(define-public (record-cohort-metrics (cohort-id uint) (metric-period uint)
                                      (wealth-growth int) (population-change int)))
```
**Owner only.** Records historical performance metrics for a cohort during a specific period.

**Parameters:**
- `cohort-id`: Cohort being measured
- `metric-period`: Period identifier (e.g., YYYYQQ)
- `wealth-growth`: Percentage wealth growth (can be negative)
- `population-change`: Percentage population change (can be negative)

**Returns:** `(ok true)` on success

---

#### transfer
```clarity
(define-public (transfer (amount uint) (sender principal) (recipient principal)))
```
Transfers cohort tokens between users (SIP-010 compliant).

**Parameters:**
- `amount`: Number of tokens to transfer
- `sender`: Token sender (must be tx-sender)
- `recipient`: Token recipient

**Returns:** `(ok true)` on success

---

#### set-protocol-paused
```clarity
(define-public (set-protocol-paused (paused bool)))
```
**Owner only.** Emergency pause/unpause mechanism to halt new investments.

**Parameters:**
- `paused`: true to pause, false to unpause

**Returns:** `(ok paused)` on success

---

#### deactivate-cohort
```clarity
(define-public (deactivate-cohort (cohort-id uint)))
```
**Owner only.** Deactivates a cohort, preventing new investments.

**Parameters:**
- `cohort-id`: Cohort to deactivate

**Returns:** `(ok true)` on success

---

### Read-Only Functions

#### get-cohort
```clarity
(define-read-only (get-cohort (cohort-id uint)))
```
Returns complete cohort information including wealth and demographic data.

---

#### get-user-position
```clarity
(define-read-only (get-user-position (user principal) (cohort-id uint)))
```
Returns user's position details in a specific cohort.

---

#### get-wealth-transfer
```clarity
(define-read-only (get-wealth-transfer (from-cohort uint) (to-cohort uint)))
```
Returns historical wealth transfer data between two cohorts.

---

#### get-cohort-metrics
```clarity
(define-read-only (get-cohort-metrics (cohort-id uint) (metric-period uint)))
```
Returns performance metrics for a cohort during a specific period.

---

#### get-balance
```clarity
(define-read-only (get-balance (user principal)))
```
Returns user's total cohort token balance across all cohorts.

---

#### get-total-supply
```clarity
(define-read-only (get-total-supply))
```
Returns total supply of cohort tokens in circulation.

---

#### get-protocol-status
```clarity
(define-read-only (get-protocol-status))
```
Returns protocol-wide statistics including total cohorts, pause status, and total wealth tracked.

---

#### calculate-position-value
```clarity
(define-read-only (calculate-position-value (user principal) (cohort-id uint)))
```
Calculates the current estimated value of a user's position in a cohort based on current wealth per capita.

---

#### get-owner
```clarity
(define-read-only (get-owner))
```
Returns the contract owner's principal.

---

## Deployment Guide

### Testnet Deployment

1. Configure testnet settings in `settings/Testnet.toml`

2. Deploy using Clarinet:
```bash
clarinet deployments generate --testnet
clarinet deployments apply --testnet
```

3. Verify deployment:
```bash
clarinet deployments check --testnet
```

### Mainnet Deployment

1. Review and update `settings/Mainnet.toml`

2. Ensure you have sufficient STX for deployment fees

3. Deploy to mainnet:
```bash
clarinet deployments generate --mainnet
clarinet deployments apply --mainnet
```

4. Initialize cohorts by calling `create-cohort` for each generational group

5. Set up oracle or admin mechanism for periodic wealth updates

### Post-Deployment Setup

After deployment, the contract owner should:

1. Create all five cohorts using `create-cohort`
2. Establish a mechanism for regular wealth data updates
3. Consider implementing multi-sig or DAO governance for owner functions
4. Set up monitoring for token minting/burning events
5. Document the wealth data sources and update frequency

## Security Notes

### Access Control

- Critical functions (`create-cohort`, `update-cohort-wealth`, `record-wealth-transfer`, `record-cohort-metrics`, `set-protocol-paused`, `deactivate-cohort`) are restricted to the contract owner
- Consider implementing multi-signature requirements or transitioning to DAO governance for production use
- The owner is set to `tx-sender` at deployment and cannot be changed

### Data Integrity

- Wealth data relies on trusted oracle inputs from the contract owner
- No built-in verification mechanism for demographic or economic data
- Consider implementing multiple oracle sources or consensus mechanisms for production

### Token Economics

- Tokens represent synthetic exposure, not actual ownership of underlying assets
- Token value is derived from cohort wealth per capita metrics
- No automatic rebalancing or redemption mechanism built into the contract

### Emergency Controls

- Protocol pause stops new investments but does not affect withdrawals
- Cohort deactivation prevents new investments in specific cohorts
- No mechanism to recover from incorrect wealth data updates

### Known Limitations

- Wealth transfer recording does not automatically validate source cohort has sufficient wealth
- Population size is static after cohort creation
- No slippage protection or minimum/maximum investment limits
- Token transfers between users do not update position tracking

### Recommendations

1. **Oracle Security**: Implement decentralized oracle network for wealth data
2. **Governance**: Transition owner controls to multi-sig or DAO
3. **Auditing**: Conduct professional security audit before mainnet deployment
4. **Monitoring**: Implement off-chain monitoring for unusual token minting/burning patterns
5. **Documentation**: Clearly communicate that tokens represent synthetic exposure, not legal claims
6. **Data Sources**: Document and verify demographic and wealth data sources
7. **Testing**: Comprehensive testing of edge cases, especially around wealth transfers and token burning
8. **Upgradability**: Consider implementing upgrade mechanisms for protocol improvements

## License

This project is provided as-is for demonstration and educational purposes.

## Disclaimer

CohortVault tokens represent synthetic exposure to demographic economic patterns and do not confer ownership rights to any underlying assets. Demographic and wealth data is provided by trusted oracles without independent verification. This protocol is experimental and should not be used for financial decisions without proper due diligence and risk assessment.
