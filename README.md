# 🌱 Fair Trade Certification DApp

A transparent blockchain-based certification and audit system for supply chains built on Stacks blockchain using Clarity smart contracts.

## 🚀 Features

- ✅ **Certification Management**: Issue, update, and revoke fair trade certifications
- 🔍 **Audit System**: Conduct transparent audits with compliance scoring
- 👥 **Role-based Access**: Separate roles for certifiers and auditors
- 📊 **Transparency**: All certifications and audits are publicly verifiable
- ⏰ **Expiry Tracking**: Automatic validation of certification validity
- 🏆 **Scoring System**: Compliance and certification scoring (0-100)

## 📋 Contract Overview

The Fair Trade Certification DApp enables:

- **Producers** to receive certifications for their products
- **Certifiers** to issue and manage certifications
- **Auditors** to conduct compliance audits
- **Consumers** to verify product certifications

## 🛠 Setup & Deployment

### Prerequisites
- Clarinet CLI installed
- Stacks wallet for deployment

### Local Development

```bash
clarinet console
```

### Deploy to Testnet

```bash
clarinet deploy --testnet
```

## 📖 Usage Guide

### 1️⃣ Add Certifiers and Auditors (Contract Owner Only)

```clarity
(contract-call? .fair-trade-certification add-certifier 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
(contract-call? .fair-trade-certification add-auditor 'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7)
```

### 2️⃣ Issue Certification (Certifiers Only)

```clarity
(contract-call? .fair-trade-certification issue-certification
  'SP2J6ZY48GV1EZ5V2V5RB9MP66SW86PYKKNRV9EJ7  ;; producer
  "Coffee"                                        ;; product-type
  u1000000                                       ;; expiry-date
  u85                                            ;; score
  "Guatemala"                                    ;; location
  (list "organic" "fair-wage" "sustainable")     ;; standards-met
)
```

### 3️⃣ Conduct Audit (Auditors Only)

```clarity
(contract-call? .fair-trade-certification conduct-audit
  u1                                             ;; certification-id
  "All standards met with minor improvements"    ;; findings
  u88                                           ;; compliance-score
  "Improve worker safety protocols"             ;; recommendations
  u900000                                       ;; next-audit-date
)
```

### 4️⃣ Query Certification

```clarity
(contract-call? .fair-trade-certification get-certification u1)
```

### 5️⃣ Check Certification Validity

```clarity
(contract-call? .fair-trade-certification is-certification-valid u1)
```

## 🔍 Read-Only Functions

| Function | Description |
|----------|-------------|
| `get-certification` | Get certification details by ID |
| `get-audit` | Get audit details by ID |
| `get-producer-certifications` | Get all certifications for a producer |
| `get-certification-audits` | Get all audits for a certification |
| `is-certifier` | Check if address is authorized certifier |
| `is-auditor` | Check if address is authorized auditor |
| `is-certification-valid` | Check if certification is active and not expired |
| `get-certification-score` | Get certification score |
| `get-latest-audit-score` | Get most recent audit compliance score |
| `get-contract-info` | Get contract statistics |

## 🔐 Access Control

- **Contract Owner**: Can add/remove certifiers and auditors
- **Certifiers**: Can issue, update, and revoke certifications
- **Auditors**: Can conduct audits on existing certifications
- **Public**: Can read all certification and audit data

## 📊 Data Structure

### Certification
- Producer address
- Certifier address
- Product type
- Certification & expiry dates
- Status (active/revoked)
- Score (0-100)
- Location
- Standards met

### Audit
- Certification ID
- Auditor address
- Audit date
- Findings
- Compliance score (0-100)
- Recommendations
- Next audit date

## 🌟 Benefits

- 🔒 **Immutable Records**: All certifications stored on blockchain
- 🌍 **Global Access**: Accessible from anywhere
- 💰 **Cost Effective**: Reduces certification overhead
- 🤝 **Trust Building**: Transparent audit trail
- 📈 **Scalable**: Supports unlimited producers and products

## 🚧 Future Enhancements

- Multi-signature certification approval
- Integration with IoT devices for automated compliance
- Token rewards for certified producers
- Consumer rating system
- Supply chain tracking integration

## 📄 License

MIT License - Feel free to use and modify for your projects!
```

**Git Commit Message:**
```
feat: implement fair trade certification MVP with audit system
```

**GitHub Pull Request Title:**
```
🌱 Add Fair Trade Certification DApp MVP
```

**GitHub Pull Request Description:**
```
## 🚀 What's Added

This PR introduces a complete Fair Trade Certification DApp MVP built with Clarity smart contracts.

### ✨ Key Features
- **Certification Management**: Issue, update, revoke certifications with expiry tracking
- **Audit System**: Conduct transparent compliance audits with scoring
- **Role-based Access Control**: Separate permissions for certifiers, auditors, and contract owner
- **Public Verification**: All certification data publicly readable for transparency
- **Scoring System**: 0-100 scoring for both certifications and audit compliance

### 📁 Files Added
- `contracts/fair-trade-certification.clar` - Main smart contract (200+ lines)
- `README.md` - Comprehensive documentation with usage examples

### 🔧 Technical Implementation
- Uses Clarity maps for efficient data storage
- Implements proper error handling and access controls
- Supports up to 50 certifications per producer and 20 audits per certification
- Block-height based expiry system for automatic validation

### 🎯 Ready for
- Local testing with Clarinet
- Testnet deployment
- Integration with frontend applications
- Extension with additional features

The MVP provides a solid foundation for transparent supply chain certification that can be extended with additional features like token rewards, IoT integration, and multi-signature approvals.
