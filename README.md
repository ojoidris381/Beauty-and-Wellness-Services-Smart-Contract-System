# Beauty and Wellness Services Smart Contract System

A comprehensive Clarity-based smart contract system for managing beauty and wellness services, built for the Stacks blockchain.

## System Overview

This system provides a complete solution for beauty and wellness service management through five interconnected smart contracts:

### Core Contracts

1. **Service Provider Contract** (`service-provider.clar`)
    - Manages beauty professional credentials and certifications
    - Tracks service provider profiles and specializations
    - Handles provider registration and verification

2. **Client Management Contract** (`client-management.clar`)
    - Stores client profiles and preferences
    - Manages product allergies and treatment history
    - Tracks client loyalty and membership status

3. **Appointment Scheduling Contract** (`appointment-scheduling.clar`)
    - Handles appointment booking and cancellation
    - Manages availability calendars
    - Tracks appointment history and status

4. **Payment and Rating Contract** (`payment-rating.clar`)
    - Processes secure payments for services
    - Manages tip distribution to providers
    - Handles service quality ratings and reviews

5. **Education Tracking Contract** (`education-tracking.clar`)
    - Tracks continuing education credits for professionals
    - Manages certification renewals
    - Records training completion and compliance

## Key Features

- **Transparent Pricing**: All service costs are clearly defined and immutable
- **Allergy Management**: Comprehensive tracking of client product allergies
- **Quality Assurance**: Rating system for service quality and provider performance
- **Professional Development**: Continuing education tracking for compliance
- **Secure Payments**: Blockchain-based payment processing with tip distribution

## Architecture

The system uses a modular approach with each contract handling specific domain logic:

- No cross-contract calls for simplified deployment and maintenance
- Pure Clarity syntax without external dependencies
- Comprehensive error handling and validation
- Gas-optimized operations for cost efficiency

## Data Types

### Service Provider
- Provider ID (uint)
- Name (string-ascii)
- Specializations (list of strings)
- Certification status (bool)
- Rating average (uint)

### Client Profile
- Client ID (uint)
- Contact information (string-ascii)
- Allergies list (list of strings)
- Preferences (string-ascii)
- Membership tier (uint)

### Appointment
- Appointment ID (uint)
- Provider ID (uint)
- Client ID (uint)
- Service type (string-ascii)
- Date/time (uint)
- Status (string-ascii)
- Price (uint)

### Payment Record
- Payment ID (uint)
- Appointment ID (uint)
- Amount (uint)
- Tip amount (uint)
- Payment status (string-ascii)

### Education Record
- Record ID (uint)
- Provider ID (uint)
- Course name (string-ascii)
- Credits earned (uint)
- Completion date (uint)

## Error Codes

- `ERR-NOT-AUTHORIZED` (u100): Unauthorized access attempt
- `ERR-INVALID-INPUT` (u101): Invalid input parameters
- `ERR-NOT-FOUND` (u102): Requested resource not found
- `ERR-ALREADY-EXISTS` (u103): Resource already exists
- `ERR-INSUFFICIENT-FUNDS` (u104): Insufficient payment amount
- `ERR-INVALID-STATUS` (u105): Invalid status for operation

## Testing

The system includes comprehensive tests using Vitest:

\`\`\`bash
npm test
\`\`\`

Tests cover:
- Contract deployment and initialization
- All public functions with various inputs
- Error conditions and edge cases
- Data integrity and validation
- Gas optimization verification

## Deployment

1. Install Clarinet CLI
2. Run `clarinet check` to validate contracts
3. Deploy contracts in dependency order
4. Initialize with required parameters

## Security Considerations

- All user inputs are validated and sanitized
- Access control implemented for sensitive operations
- Immutable pricing prevents manipulation
- Comprehensive error handling prevents exploits

## Future Enhancements

- Integration with external payment processors
- Mobile app connectivity
- Advanced analytics and reporting
- Multi-location support for chains
