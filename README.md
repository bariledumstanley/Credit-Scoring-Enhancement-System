# Credit Scoring Enhancement System

A comprehensive credit scoring system built on Stacks blockchain using Clarity smart contracts. This system enhances traditional credit scoring by incorporating alternative data sources for more accurate and inclusive creditworthiness assessment.

## Overview

The Credit Scoring Enhancement System leverages multiple data sources to provide a holistic view of an individual's creditworthiness:

- **Utility Payment History**: Tracks electricity, water, gas, and internet payment patterns
- **Rental Payment Tracking**: Monitors rent payment consistency and history
- **Social Media Behavior Analysis**: Analyzes social media activity for creditworthiness indicators
- **Employment Verification**: Verifies employment status and income stability
- **Educational Background**: Integrates educational achievements and skill certifications
- **Real-time Monitoring**: Provides continuous credit score updates and monitoring

## Architecture

The system consists of five main smart contracts:

1. **Core Credit Scoring Contract** (`credit-core.clar`)
    - Main credit score calculation and management
    - User registration and profile management
    - Score aggregation from all data sources

2. **Utility Payment Tracker** (`utility-payments.clar`)
    - Records utility payment history
    - Calculates payment consistency scores
    - Manages utility provider integrations

3. **Rental Payment Tracker** (`rental-payments.clar`)
    - Tracks rental payment history
    - Monitors lease compliance
    - Calculates rental reliability scores

4. **Social & Employment Verifier** (`social-employment.clar`)
    - Social media behavior analysis
    - Employment verification and income tracking
    - Professional network assessment

5. **Real-time Monitor** (`realtime-monitor.clar`)
    - Continuous score updates
    - Alert system for score changes
    - Historical score tracking

## Key Features

### Alternative Data Integration
- **Utility Payments**: Electricity, water, gas, internet, phone bills
- **Rental History**: Monthly rent payments, lease violations, property maintenance
- **Social Indicators**: Professional networking, financial responsibility indicators
- **Employment Data**: Job stability, income consistency, career progression
- **Education**: Degrees, certifications, skill assessments

### Real-time Processing
- Instant score updates when new data is available
- Automated alerts for significant score changes
- Historical trend analysis and reporting

### Privacy & Security
- Blockchain-based immutable records
- User-controlled data sharing permissions
- Encrypted sensitive information storage

## Data Sources

### Primary Sources
1. **Utility Companies**: Payment history, account status
2. **Property Management**: Rent payments, lease compliance
3. **Social Platforms**: Professional behavior, financial discussions
4. **Employers**: Income verification, employment duration
5. **Educational Institutions**: Degree verification, skill certifications

### Score Components
- **Payment History (40%)**: Utility and rental payment consistency
- **Employment Stability (25%)**: Job tenure and income reliability
- **Social Indicators (15%)**: Professional network and financial behavior
- **Educational Background (10%)**: Formal education and skill certifications
- **Account Management (10%)**: Overall financial responsibility

## Getting Started

### Prerequisites
- Clarinet CLI installed
- Node.js 18+ for testing
- Stacks wallet for deployment

### Installation
\`\`\`bash
# Clone the repository
git clone <repository-url>
cd credit-scoring-system

# Install dependencies
npm install

# Run tests
npm test

# Deploy contracts (testnet)
clarinet deploy --testnet
\`\`\`

### Usage

#### Register a New User
```clarity
(contract-call? .credit-core register-user "user-id" "John Doe")
