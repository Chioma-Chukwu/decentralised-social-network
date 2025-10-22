## Overview

This PR implements a decentralised social networking platform built on Stacks blockchain, designed to empower users with complete control over their data while enabling creators to monetize their content without platform fees.

## Changes

### Smart Contracts Added

#### 1. user-sovereignty.clar (331 lines)

Core contract managing user rights, governance, and privacy:

- **User Profile Management**: Register users with customizable privacy levels, data portability, and full deletion rights
- **Democratic Governance**: Proposal creation and community voting system for platform policy decisions
- **Content Moderation**: Transparent, community-based reporting system with appeals process
- **Privacy Controls**: Granular privacy settings for visibility, data sharing, analytics opt-in, and third-party access
- **Data Sovereignty**: Complete user control over personal data with export and deletion capabilities

**Key Features:**
- User registration with privacy level configuration (0-100)
- Data export and portability for user migration
- Democratic proposal voting with time-bound execution
- Community-driven content moderation with transparent appeals
- Comprehensive privacy management tools

#### 2. creator-economy.clar (385 lines)

Contract facilitating direct creator monetization and community support:

- **Creator Profiles**: Bio management, earnings tracking, supporter metrics
- **Content Publishing**: On-chain content registry with view tracking and earnings
- **Direct Support**: Zero-fee tipping system for supporters to fund creators directly
- **Funding Campaigns**: Time-bound crowdfunding campaigns with goal tracking
- **Collaboration Tools**: Revenue-split agreements and project partnerships
- **Content Promotion**: Transparent promotion system based on creator intent

**Key Features:**
- Zero platform fees on all transactions
- Direct STX transfers from supporters to creators
- Crowdfunding campaigns with flexible duration
- Collaboration proposals with configurable revenue splits
- Content promotion without algorithmic suppression

## Technical Details

### Data Structures

**user-sovereignty.clar:**
- 6 primary data maps (user-profiles, deletion-requests, proposals, votes, moderation-reports, moderation-appeals, privacy-settings)
- 3 counters (proposal-nonce, moderation-nonce, privacy-score-threshold)
- 7 read-only functions
- 11 public functions

**creator-economy.clar:**
- 7 primary data maps (creator-profiles, content-registry, creator-support, funding-campaigns, campaign-backers, collaborations, promotion-settings)
- 4 counters (content-nonce, campaign-nonce, collaboration-nonce, minimum-support-amount)
- 7 read-only functions
- 10 public functions

### Security Features

- Proper authorization checks using `tx-sender` and `asserts!`
- Data validation for inputs (string lengths, numeric ranges)
- Time-bound voting and campaigns using `stacks-block-height`
- Privacy threshold enforcement
- Error handling with descriptive error codes

### Design Principles

- **No Cross-Contract Calls**: Contracts are self-contained and independent
- **User Sovereignty**: Users maintain complete control of their data
- **Zero Platform Fees**: Direct peer-to-peer value transfer
- **Transparency**: All actions and decisions recorded on-chain
- **Democratic Governance**: Community-driven platform evolution

## Testing

Contracts compiled successfully with `clarinet check`:
- ✔ 2 contracts checked
- 0 syntax errors
- All Clarity semantics validated

## Deployment Configuration

- Configured for Devnet, Testnet, and Mainnet in `settings/` directory
- Package.json updated with dependencies
- Clarinet.toml configured with both contracts

## Impact

This platform represents a paradigm shift in social networking:

1. **Users** gain complete ownership and portability of their data
2. **Creators** receive 100% of supporter contributions without platform cuts
3. **Community** participates in governance and content moderation decisions
4. **Transparency** in all algorithmic decisions and content promotion

## Future Enhancements

Potential extensions to consider:
- NFT integration for content ownership
- Token-based incentive systems for moderators
- Advanced analytics dashboards
- Decentralized storage integration (IPFS/Arweave)
- Mobile SDK for broader accessibility

---

**Contracts:** user-sovereignty.clar, creator-economy.clar  
**Total Lines:** 716 lines of Clarity code  
**Test Coverage:** Test scaffolds generated for both contracts
