# College Textbook Exchange

A blockchain-based student marketplace facilitating textbook buying, selling, and rental with price comparison, semester scheduling, and secure exchange coordination.

## Overview

The College Textbook Exchange system provides a decentralized platform for students to buy, sell, and rent textbooks efficiently. The system matches buyers with sellers, facilitates rentals, compares prices, coordinates exchanges, and manages return logistics.

## Features

### Listing Management
- Create textbook listings with detailed information
- Set sale and rental prices
- Track listing status and availability
- Update condition and availability

### Transaction Processing
- Match buyers with sellers automatically
- Process purchase transactions
- Handle rental agreements with due dates
- Coordinate textbook exchanges

### Price Comparison
- Compare prices across multiple listings
- Track market rates for textbooks
- Historical price data
- Best price recommendations

### Rental System
- Create rental agreements with terms
- Track rental periods and due dates
- Manage rental returns
- Calculate rental fees

### Exchange Coordination
- Schedule pickup and delivery
- Track exchange status
- Coordinate meeting locations
- Confirm transaction completion

## Smart Contract Architecture

### Core Components

**Textbook Exchange Manager**
- Processes textbook listings and transactions
- Manages rental agreements and returns
- Coordinates buyer-seller matching
- Tracks exchange logistics

**Data Structures**
- Listings: Textbook details, pricing, and availability
- Transactions: Purchase and rental records
- Rentals: Active rental agreements
- Exchanges: Coordination and logistics

## Technical Specifications

### Built With
- **Clarity Smart Contracts**: Core business logic
- **Stacks Blockchain**: Decentralized infrastructure
- **Clarinet**: Development and testing framework

### Key Data Types
- `uint`: Listing IDs, prices, dates
- `string-ascii`: Titles, ISBN, conditions
- `principal`: Student identifiers
- `bool`: Availability flags

## Use Cases

1. **Students**: Buy, sell, and rent textbooks affordably
2. **Semester Transitions**: Efficient textbook turnover between semesters
3. **Budget Management**: Access to discounted course materials
4. **Sustainability**: Reduce textbook waste through reuse
5. **Campus Communities**: Local exchange coordination

## Benefits

- **Cost Savings**: Affordable textbooks for students
- **Transparency**: Clear pricing and condition information
- **Security**: Blockchain-verified transactions
- **Convenience**: Simplified exchange process
- **Community**: Student-to-student marketplace

## Getting Started

### Prerequisites
- Clarinet installed
- Stacks wallet configured
- Understanding of Clarity smart contracts

### Installation

```bash
git clone <repository-url>
cd College-textbook-exchange
clarinet check
clarinet test
```

## Security Considerations

- Only listing owners can update their listings
- Transaction validation ensures fair exchanges
- Rental returns tracked with due dates
- Exchange coordination requires mutual confirmation

## License

This project is licensed under the MIT License.
