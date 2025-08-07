# Smart Contract Public Check Cashing and Payday Loan Regulation System

A comprehensive blockchain-based regulatory system for overseeing check cashing services and payday loan operations, ensuring consumer protection and fair lending practices.

## System Overview

This system consists of five interconnected smart contracts that work together to regulate financial services:

### 1. Check Cashing Service Licensing Contract
- Issues and manages permits for check cashing businesses
- Monitors and regulates fees charged by service providers
- Tracks license renewals and compliance status
- Maintains registry of authorized operators

### 2. Payday Loan Regulation Contract
- Enforces interest rate caps on short-term loans
- Implements borrowing limits per consumer
- Tracks loan terms and repayment schedules
- Prevents predatory lending practices

### 3. Consumer Protection Compliance Contract
- Ensures lenders follow fair lending practices
- Mandates proper disclosure requirements
- Tracks consumer complaints and resolutions
- Enforces transparency in loan terms

### 4. Debt Collection Oversight Contract
- Regulates collection practices for delinquent loans
- Sets guidelines for contact frequency and methods
- Tracks collection agency compliance
- Protects consumers from harassment

### 5. Financial Counseling Referral Contract
- Connects borrowers with financial education resources
- Maintains directory of certified counseling services
- Tracks counseling completion and outcomes
- Provides incentives for financial literacy

## Key Features

- **Regulatory Compliance**: Automated enforcement of lending regulations
- **Consumer Protection**: Built-in safeguards against predatory practices
- **Transparency**: Public record of all regulatory actions
- **Accountability**: Immutable audit trail for all transactions
- **Accessibility**: Easy access to financial counseling resources

## Contract Architecture

Each contract operates independently while maintaining data consistency across the system. The contracts use standardized error codes and data structures for seamless integration.

### Data Types
- \`uint\`: Unsigned integers for amounts, rates, and counts
- \`principal\`: Stacks addresses for users and businesses
- \`bool\`: Boolean flags for status tracking
- \`(string-ascii 50)\`: Text fields for names and descriptions

### Error Handling
All contracts implement comprehensive error handling with descriptive error codes:
- \`ERR-NOT-AUTHORIZED\`: Unauthorized access attempts
- \`ERR-INVALID-INPUT\`: Invalid parameter values
- \`ERR-NOT-FOUND\`: Requested resource doesn't exist
- \`ERR-ALREADY-EXISTS\`: Duplicate resource creation
- \`ERR-INSUFFICIENT-FUNDS\`: Inadequate balance for operations

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository
2. Install dependencies: \`npm install\`
3. Run tests: \`npm test\`
4. Deploy contracts: \`clarinet deploy\`

### Testing

The test suite uses Vitest and covers:
- Contract deployment and initialization
- Core functionality for each contract
- Error handling and edge cases
- Integration between contracts
- Regulatory compliance scenarios

Run tests with: \`npm run test\`

## Usage Examples

### Licensing a Check Cashing Business
\`\`\`clarity
(contract-call? .check-cashing-licensing issue-license
"Quick Cash Services"
u250 ;; $2.50 max fee
u365) ;; 1 year license
\`\`\`

### Setting Payday Loan Limits
\`\`\`clarity
(contract-call? .payday-loan-regulation set-rate-cap u36) ;; 36% APR cap
(contract-call? .payday-loan-regulation set-borrowing-limit u500) ;; $500 max
\`\`\`

### Registering for Financial Counseling
\`\`\`clarity
(contract-call? .financial-counseling register-counselor
"Financial Freedom Center"
"Certified debt counseling services")
\`\`\`

## Regulatory Compliance

This system helps ensure compliance with:
- Truth in Lending Act (TILA)
- Fair Debt Collection Practices Act (FDCPA)
- Consumer Financial Protection Bureau (CFPB) regulations
- State-specific payday lending laws
- Check cashing service regulations

## Security Considerations

- All administrative functions require proper authorization
- Input validation prevents malicious data entry
- Rate limiting prevents spam and abuse
- Immutable records ensure audit trail integrity
- Multi-signature support for critical operations

## Contributing

Please read our contributing guidelines and submit pull requests for any improvements.

## License

This project is licensed under the MIT License - see the LICENSE file for details.
