# NutriGen

A comprehensive blockchain-based smart contract platform for personalized health services, covering nutrigenomics, custom supplement technology, and metabolic profiling with robust privacy controls.

## Overview

NutriGen is a Clarity smart contract deployed on the Stacks blockchain that enables secure, privacy-preserving management of personalized health data and services. The platform uses a token-based economy (NutriGen Health Credits - NGC) to facilitate access to genomic analysis, metabolic profiling, and custom supplement prescriptions while maintaining user data sovereignty.

## Features

### Core Functionality

- **User Health Profiles**: Create and manage comprehensive health profiles with customizable privacy levels
- **Genomic Data Management**: Store genomic data hashes on-chain while keeping sensitive data off-chain
- **Metabolic Profiling**: Track metabolic data over time with baseline establishment
- **Custom Supplement Prescriptions**: Healthcare providers can create personalized supplement formulas
- **Token Economy**: SIP-010 compliant fungible token (NGC) for service access
- **Data Sharing Controls**: Granular permissions for sharing health data with researchers
- **Service Marketplace**: Credit-based system for accessing health services

### Privacy & Security

- **Privacy Levels**: Three-tier privacy system (private, anonymous-research, public)
- **Data Hashing**: Sensitive data stored as cryptographic hashes
- **Access Control**: User-controlled data sharing with granular permissions
- **Authorization**: Role-based access for prescribers and administrators

### Service Types

1. **Nutrigenomics Services** (Service Type 1): Genetic analysis and nutrition recommendations
2. **Custom Supplements** (Service Type 2): Personalized supplement formulations
3. **Metabolic Profiling** (Service Type 3): Comprehensive metabolic analysis

## Technical Specifications

- **Blockchain**: Stacks
- **Language**: Clarity (Version 3)
- **Token Standard**: SIP-010 Fungible Token
- **Token Symbol**: NGC
- **Token Name**: NutriGen Health Credits
- **Decimals**: 0
- **Initial Signup Credits**: 100 NGC

### Contract Architecture

The contract implements the following data structures:

- **user-profiles**: Main user health profile storage
- **supplement-prescriptions**: Custom supplement prescription records
- **service-prices**: Dynamic pricing for each service type
- **service-access**: User service utilization tracking
- **data-sharing**: Granular data access permissions
- **metabolic-profiles**: Metabolic baseline and tracking data

### Error Codes

- `u100`: Owner-only operation
- `u101`: Not authorized
- `u102`: Invalid profile
- `u103`: Profile already exists
- `u104`: Insufficient credits
- `u105`: Service not found
- `u106`: Invalid price
- `u107`: Data already shared
- `u108`: Data not shared

## Installation

### Prerequisites

- [Clarinet](https://github.com/hirosystems/clarinet) v1.0.0 or higher
- [Node.js](https://nodejs.org/) v14 or higher (for testing)
- [Stacks Wallet](https://www.hiro.so/wallet) for testnet/mainnet deployment

### Setup

1. Clone the repository:
```bash
git clone <repository-url>
cd NutriGen
```

2. Navigate to the contract directory:
```bash
cd NutriGen_contract
```

3. Install dependencies:
```bash
npm install
```

4. Check contract syntax:
```bash
clarinet check
```

5. Run the development console:
```bash
clarinet console
```

## Usage Examples

### Platform Initialization

The contract owner must initialize the platform before use:

```clarity
(contract-call? .NutriGen initialize-platform)
```

This sets default service prices:
- Genomics: 50 NGC
- Supplements: 30 NGC
- Metabolic: 40 NGC

### User Registration

Register a new user profile with privacy level:

```clarity
;; Privacy levels: 0=private, 1=anonymous-research, 2=public
(contract-call? .NutriGen register-profile u0)
```

Returns a unique profile ID and mints 100 initial NGC credits.

### Update Genomic Data

Store genomic data hash (off-chain data reference):

```clarity
(contract-call? .NutriGen update-genomic-data 0x1234567890abcdef1234567890abcdef1234567890abcdef1234567890abcdef)
```

### Update Metabolic Data

Add metabolic profile data:

```clarity
(contract-call? .NutriGen update-metabolic-data 0xabcdef1234567890abcdef1234567890abcdef1234567890abcdef1234567890)
```

### Create Supplement Prescription

Healthcare providers can create prescriptions:

```clarity
(contract-call? .NutriGen create-supplement-prescription
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    0x1111111111111111111111111111111111111111111111111111111111111111
    "Take 2 capsules daily with food"
    u90)
```

Parameters:
- User principal address
- Formula hash (32 bytes)
- Dosage instructions (max 256 characters)
- Duration in days

### Purchase Service Access

Use credits to access services:

```clarity
;; Purchase genomics service (costs 50 NGC)
(contract-call? .NutriGen purchase-service u1)

;; Purchase supplement service (costs 30 NGC)
(contract-call? .NutriGen purchase-service u2)

;; Purchase metabolic service (costs 40 NGC)
(contract-call? .NutriGen purchase-service u3)
```

### Grant Data Access to Researchers

Share specific data types with researchers:

```clarity
(contract-call? .NutriGen grant-data-access
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG
    true   ;; Allow genomic access
    false) ;; Deny metabolic access
```

### Revoke Data Access

Remove previously granted permissions:

```clarity
(contract-call? .NutriGen revoke-data-access 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Transfer Credits

Send NGC tokens to another user:

```clarity
(contract-call? .NutriGen transfer-credits u50 'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

### Query Functions

Check credit balance:

```clarity
(contract-call? .NutriGen get-credit-balance 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Get user profile:

```clarity
(contract-call? .NutriGen get-user-profile 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM)
```

Get service price:

```clarity
(contract-call? .NutriGen get-service-price u1)
```

Get prescription details:

```clarity
(contract-call? .NutriGen get-prescription 'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM u1)
```

Get platform statistics:

```clarity
(contract-call? .NutriGen get-platform-stats)
```

Check data access permissions:

```clarity
(contract-call? .NutriGen can-access-genomic-data
    'ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM
    'ST2CY5V39NHDPWSXMW9QDT3HC3GD6Q6XX4CFRK9AG)
```

## Contract Functions Documentation

### Public Functions

#### Administrative Functions

**initialize-platform**
- Description: Initializes the platform with default service prices
- Access: Contract owner only
- Parameters: None
- Returns: `(response bool uint)`

**set-service-price**
- Description: Updates the credit price for a specific service
- Access: Contract owner only
- Parameters: `service-type uint`, `price uint`
- Returns: `(response bool uint)`

**mint-credits**
- Description: Mints new NGC tokens for rewards or promotions
- Access: Contract owner only
- Parameters: `recipient principal`, `amount uint`
- Returns: `(response bool uint)`

**set-platform-status**
- Description: Enables or disables the platform
- Access: Contract owner only
- Parameters: `active bool`
- Returns: `(response bool uint)`

#### User Profile Functions

**register-profile**
- Description: Creates a new user health profile
- Access: Public (one per user)
- Parameters: `privacy-level uint` (0=private, 1=anonymous-research, 2=public)
- Returns: `(response uint uint)` - Returns profile ID

**update-genomic-data**
- Description: Updates genomic data hash for the user
- Access: Profile owner only
- Parameters: `data-hash (buff 32)`
- Returns: `(response bool uint)`

**update-metabolic-data**
- Description: Updates metabolic profile data hash
- Access: Profile owner only
- Parameters: `data-hash (buff 32)`
- Returns: `(response bool uint)`

#### Prescription Functions

**create-supplement-prescription**
- Description: Creates a custom supplement prescription for a user
- Access: Authorized prescribers
- Parameters: `user principal`, `formula-hash (buff 32)`, `dosage (string-ascii 256)`, `duration uint`
- Returns: `(response uint uint)` - Returns prescription ID

**deactivate-prescription**
- Description: Deactivates an active prescription
- Access: Prescription owner only
- Parameters: `prescription-id uint`
- Returns: `(response bool uint)`

#### Service Access Functions

**purchase-service**
- Description: Purchase access to a health service using credits
- Access: Registered users
- Parameters: `service-type uint` (1=genomics, 2=supplements, 3=metabolic)
- Returns: `(response bool uint)`

**transfer-credits**
- Description: Transfer NGC tokens to another user
- Access: Registered users
- Parameters: `amount uint`, `recipient principal`
- Returns: `(response bool uint)`

#### Data Sharing Functions

**grant-data-access**
- Description: Grant data access permissions to a researcher
- Access: Profile owner only
- Parameters: `researcher principal`, `allow-genomic bool`, `allow-metabolic bool`
- Returns: `(response bool uint)`

**revoke-data-access**
- Description: Revoke previously granted data access
- Access: Profile owner only
- Parameters: `researcher principal`
- Returns: `(response bool uint)`

### Read-Only Functions

**get-user-profile**
- Parameters: `user principal`
- Returns: `(optional user-profile)`

**get-credit-balance**
- Parameters: `user principal`
- Returns: `(response uint uint)`

**get-service-price**
- Parameters: `service-type uint`
- Returns: `(optional uint)`

**get-prescription**
- Parameters: `user principal`, `prescription-id uint`
- Returns: `(optional prescription-data)`

**get-prescription-count**
- Parameters: `user principal`
- Returns: `uint`

**get-service-access**
- Parameters: `user principal`, `service-type uint`
- Returns: `(optional service-access-data)`

**get-data-sharing-permission**
- Parameters: `owner principal`, `researcher principal`
- Returns: `(optional sharing-permissions)`

**get-metabolic-profile**
- Parameters: `user principal`
- Returns: `(optional metabolic-data)`

**get-platform-stats**
- Parameters: None
- Returns: `(response platform-statistics uint)`

**can-access-genomic-data**
- Parameters: `owner principal`, `accessor principal`
- Returns: `(response bool uint)`

**can-access-metabolic-data**
- Parameters: `owner principal`, `accessor principal`
- Returns: `(response bool uint)`

**SIP-010 Token Functions:**
- `get-name`: Returns "NutriGen Health Credits"
- `get-symbol`: Returns "NGC"
- `get-decimals`: Returns 0
- `get-total-supply`: Returns total NGC in circulation

## Deployment Guide

### Testnet Deployment

1. Configure your Stacks wallet in `settings/Testnet.toml`:
```toml
[accounts.deployer]
mnemonic = "your testnet mnemonic here"
```

2. Check the contract:
```bash
clarinet check
```

3. Deploy to testnet:
```bash
clarinet deploy --testnet
```

4. Initialize the platform after deployment:
```bash
clarinet run --testnet "(contract-call? .NutriGen initialize-platform)"
```

### Mainnet Deployment

1. Update `settings/Mainnet.toml` with production configuration:
```toml
[accounts.deployer]
mnemonic = "your mainnet mnemonic here"
```

2. Perform thorough testing on testnet first

3. Deploy to mainnet:
```bash
clarinet deploy --mainnet
```

4. Verify contract deployment:
```bash
clarinet run --mainnet "(contract-call? .NutriGen get-platform-stats)"
```

5. Initialize platform:
```bash
clarinet run --mainnet "(contract-call? .NutriGen initialize-platform)"
```

### Post-Deployment Steps

1. Verify all service prices are set correctly
2. Test user registration flow
3. Verify token minting and transfers
4. Test service purchase functionality
5. Validate data sharing permissions
6. Monitor platform statistics

## Security Notes

### Best Practices

1. **Data Privacy**
   - Never store raw health data on-chain
   - Use cryptographic hashes (SHA-256) for data references
   - Implement proper encryption for off-chain data storage
   - Respect user privacy level settings

2. **Access Control**
   - Contract owner has privileged access - secure the deployment wallet
   - Implement multi-signature for critical admin functions in production
   - Regularly audit data sharing permissions
   - Validate prescriber credentials off-chain before authorization

3. **Token Security**
   - Users should secure their private keys
   - Monitor unusual credit transfer patterns
   - Implement rate limiting for credit minting
   - Regular audits of total supply vs. expected supply

4. **Smart Contract Security**
   - All user inputs are validated
   - Integer overflow protection via Clarity's safe math
   - No reentrancy vulnerabilities due to Clarity design
   - Explicit error handling for all failure cases

### Audit Considerations

Before production use, conduct security audits focusing on:

- Access control mechanisms
- Token economics and minting controls
- Data privacy guarantees
- State consistency validation
- Edge cases in prescription management
- Gas optimization for high-volume operations

### Known Limitations

1. **Prescription Authorization**: Current implementation allows any principal to create prescriptions. Production deployments should implement off-chain prescriber verification.

2. **Data Storage**: Contract stores hashes only. A complementary off-chain system is required for actual health data storage.

3. **Privacy Levels**: Privacy level changes after profile creation are not implemented. Users should choose carefully during registration.

4. **Credit Recovery**: No mechanism for credit recovery if sent to invalid addresses. Users should verify recipient addresses.

### Compliance Notes

- HIPAA compliance requires proper off-chain data handling
- GDPR considerations for EU users (right to be forgotten)
- Consult legal counsel for healthcare data regulations in your jurisdiction
- Ensure proper informed consent mechanisms before data collection

### Emergency Procedures

**Platform Shutdown**: The contract owner can disable the platform using `set-platform-status` in case of emergency.

```clarity
(contract-call? .NutriGen set-platform-status false)
```

**Service Suspension**: Adjust service prices to effectively disable specific services without platform-wide shutdown.

## Testing

Run the test suite:

```bash
clarinet test
```

Run specific test file:

```bash
clarinet test tests/NutriGen_test.ts
```

### Test Coverage

Ensure tests cover:
- User registration and profile management
- Service purchases with sufficient/insufficient credits
- Prescription creation and deactivation
- Data sharing grant and revocation
- Admin functions and access controls
- Token transfers and balance queries
- Edge cases and error conditions

## Contributing

Contributions are welcome! Please ensure:

1. All tests pass before submitting pull requests
2. Add tests for new features
3. Follow Clarity best practices
4. Update documentation for API changes
5. Consider privacy and security implications

## License

[Specify your license here]

## Support

For questions, issues, or feature requests, please open an issue in the repository.

## Acknowledgments

Built on the Stacks blockchain using Clarity smart contract language. Special thanks to the Stacks community and healthcare professionals who provided domain expertise.
