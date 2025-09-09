# SpaceColony - Intergalactic Resource Distribution System

A decentralized smart contract system built on Stacks blockchain for managing mining operations and distributing crystal resources among colonist shareholders in a space colony setting.

## Overview

SpaceColony is a blockchain-based resource management system that enables:
- **Decentralized Governance**: Colony commander manages operations and share distribution
- **Fair Resource Distribution**: Proportional crystal allocation based on colonist shareholdings
- **Mining Site Management**: Establish, operate, and shutdown mining operations
- **Share Trading**: Peer-to-peer trading of colony shares between colonists
- **Transparent Operations**: All transactions and allocations recorded on-chain

## Features

### 🏛️ Governance System
- Colony Commander has administrative privileges
- Secure permission system for critical operations
- Transparent decision-making process

### ⚡ Resource Management
- Proportional crystal distribution based on shareholdings
- One-time harvesting per site per colonist
- Operational status tracking for mining sites

### 📈 Share Economy
- Initial share allocation by Colony Commander
- Peer-to-peer share trading system
- Real-time share balance tracking

### 🏭 Mining Operations
- Dynamic mining site establishment
- Automatic crystal-per-share calculations
- Site operational status management

## Contract Architecture

### Constants
```clarity
COLONY_COMMANDER: The deployer address with administrative privileges
ERR_COMMANDER_ONLY (300): Only Colony Commander can perform this action
ERR_NOT_COLONIST (301): User has no shares allocated
ERR_INSUFFICIENT_SHARES (302): Not enough shares for operation
ERR_ALREADY_HARVESTED (303): Resources already harvested from this site
ERR_NO_RESOURCES (304): No resources available for harvesting
ERR_INVALID_SHARES (305): Invalid share amount specified
ERR_MINING_SITE_NOT_FOUND (306): Mining site does not exist
```

### Data Structures

#### State Variables
- `total-colony-shares`: Total shares in the colony (default: 1,000,000)
- `mining-site-id`: Counter for mining site identification

#### Maps
- `colonist-shares`: Maps colonist addresses to their share amounts
- `mining-sites`: Stores mining site data including crystals and operational status
- `resource-harvests`: Tracks which colonists have harvested from which sites

## Public Functions

### Administrative Functions (Commander Only)

#### `assign-colonist-shares`
Allocates shares to a colonist.
```clarity
(assign-colonist-shares (colonist principal) (share-amount uint))
```
- **Parameters**: 
  - `colonist`: Address of the colonist receiving shares
  - `share-amount`: Number of shares to allocate (must be > 0)
- **Returns**: `(ok true)` on success
- **Restrictions**: Only Colony Commander

#### `establish-mining-site`
Creates a new operational mining site.
```clarity
(establish-mining-site (total-crystals uint))
```
- **Parameters**:
  - `total-crystals`: Total crystals available at this site
- **Returns**: Site ID of the newly created mining site
- **Restrictions**: Only Colony Commander
- **Note**: Automatically calculates crystals-per-share based on total colony shares

#### `shutdown-site`
Disables a mining site, preventing further harvesting.
```clarity
(shutdown-site (site-id uint))
```
- **Parameters**:
  - `site-id`: ID of the mining site to shutdown
- **Returns**: `(ok true)` on success
- **Restrictions**: Only Colony Commander

### Colonist Functions

#### `trade-shares`
Transfer shares from sender to another colonist.
```clarity
(trade-shares (recipient principal) (share-amount uint))
```
- **Parameters**:
  - `recipient`: Address receiving the shares
  - `share-amount`: Number of shares to transfer
- **Returns**: `(ok true)` on success
- **Requirements**: Sender must have sufficient shares

#### `harvest-resources`
Claim crystal resources from a mining site.
```clarity
(harvest-resources (site-id uint))
```
- **Parameters**:
  - `site-id`: ID of the mining site to harvest from
- **Returns**: Amount of crystals harvested
- **Requirements**: 
  - Must own shares
  - Site must be operational
  - Cannot have already harvested from this site

## Read-Only Functions

### `get-colonist-shares`
Returns the number of shares owned by a colonist.
```clarity
(get-colonist-shares (colonist principal))
```

### `get-mining-site`
Retrieves complete mining site information.
```clarity
(get-mining-site (site-id uint))
```
Returns:
```clarity
{
    total-crystals: uint,
    crystals-per-share: uint,
    discovered-at: uint,
    is-operational: bool
}
```

### `has-harvested-resources`
Checks if a colonist has already harvested from a specific site.
```clarity
(has-harvested-resources (site-id uint) (colonist principal))
```

### `get-total-colony-shares`
Returns the total number of shares in the colony.
```clarity
(get-total-colony-shares)
```

### `get-current-site-id`
Returns the ID of the most recently created mining site.
```clarity
(get-current-site-id)
```

### `get-potential-yield`
Calculates potential crystal yield for a colonist at a specific site.
```clarity
(get-potential-yield (colonist principal) (site-id uint))
```

## Usage Examples

### Setting Up a Colony

1. **Deploy Contract**: The deployer becomes the Colony Commander
2. **Allocate Initial Shares**:
   ```clarity
   (assign-colonist-shares 'SP1234...ABCD u50000)  ;; 5% of total shares
   (assign-colonist-shares 'SP5678...EFGH u25000)  ;; 2.5% of total shares
   ```

3. **Establish First Mining Site**:
   ```clarity
   (establish-mining-site u1000000)  ;; 1M crystals available
   ```

### Colonist Operations

1. **Check Share Balance**:
   ```clarity
   (get-colonist-shares 'SP1234...ABCD)  ;; Returns u50000
   ```

2. **Calculate Potential Earnings**:
   ```clarity
   (get-potential-yield 'SP1234...ABCD u1)  ;; For site ID 1
   ```

3. **Harvest Resources**:
   ```clarity
   (harvest-resources u1)  ;; Harvest from site 1
   ```

4. **Trade Shares**:
   ```clarity
   (trade-shares 'SP5678...EFGH u10000)  ;; Send 10k shares
   ```

## Economic Model

### Share Distribution Formula
```
Crystal Yield = Colonist Shares × Crystals Per Share
Crystals Per Share = Total Site Crystals ÷ Total Colony Shares
```

### Example Calculation
- Total Colony Shares: 1,000,000
- Mining Site Crystals: 500,000
- Colonist Shares: 50,000 (5%)
- Crystals Per Share: 500,000 ÷ 1,000,000 = 0.5
- Colonist Yield: 50,000 × 0.5 = 25,000 crystals

## Security Features

- **Permission Control**: Critical functions restricted to Colony Commander
- **Double-Harvest Prevention**: Each colonist can only harvest once per site
- **Input Validation**: All inputs validated for positive values and existence
- **State Consistency**: Share transfers and allocations maintain proper balances

## Deployment Instructions

1. Deploy the contract to Stacks blockchain
2. The deploying address becomes the Colony Commander
3. Begin allocating shares to colonists
4. Establish mining sites as resources are discovered
5. Colonists can begin trading shares and harvesting resources

## Development and Testing

### Prerequisites
- Stacks CLI
- Clarinet (for local testing)
- Stacks wallet for testnet deployment

### Local Testing
```bash
clarinet console
clarinet test
```

### Testnet Deployment
```bash
clarinet deploy --testnet
```

## Governance Considerations

- **Commander Succession**: Consider implementing a governance mechanism for Commander transitions
- **Emergency Shutdowns**: All sites can be shutdown by the Commander if needed
- **Share Cap Management**: Monitor total share distribution to prevent over-allocation
- **Fair Distribution**: Ensure equitable share allocation policies

## Future Enhancements

- **Multi-signature Colony Command**: Distribute administrative power
- **Automated Mining Discovery**: Oracle integration for new site detection
- **Crystal Staking**: Allow crystal holders to stake for additional rewards
- **Colony Voting**: Implement colonist voting on major decisions
- **Resource Trading Markets**: Direct crystal trading between colonists