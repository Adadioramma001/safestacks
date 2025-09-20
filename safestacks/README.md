# SafeStacks 

**A secure multi-signature vault system built on the Stacks blockchain**

SafeStacks is an advanced multi-signature vault contract that provides enhanced security features for managing STX tokens. It implements guardian-based access control, time-delayed withdrawals, and daily spending limits to ensure maximum protection for your digital assets.

##  Features

### Core Security Features
- **Multi-Signature Vault Operations**: Require multiple guardian approvals before executing any transaction
- **Guardian Management**: Add or remove vault guardians with proper authorization
- **Configurable Security Thresholds**: Set the minimum number of guardian approvals required
- **Time-Delayed Secured Withdrawals**: Implement mandatory waiting periods for large withdrawals

### Advanced Protection
- **Daily Withdrawal Limits**: Set and enforce daily spending limits per guardian
- **Vault Operation Tracking**: Complete audit trail of all vault activities
- **Block Height Management**: Built-in timing mechanisms for security delays
- **Approval Verification**: Comprehensive validation of guardian permissions

##  Quick Start

### Prerequisites
- Stacks blockchain development environment
- Clarinet CLI tool installed
- Basic understanding of Clarity smart contracts

### Installation

1. Clone the repository:
```bash
git clone https://github.com/your-org/safestacks.git
cd safestacks
```

2. Install dependencies:
```bash
clarinet requirements
```

3. Run tests:
```bash
clarinet test
```

### Basic Usage

#### 1. Initialize Your SafeStacks Vault

```clarity
(contract-call? .safestacks-vault initialize-safestacks-vault 
  (list 'SP1... 'SP2... 'SP3...)  ;; List of guardian addresses
  u2                              ;; Require 2 guardian approvals
)
```

#### 2. Propose a Vault Operation

```clarity
(contract-call? .safestacks-vault propose-vault-operation 
  'SP1ABC...                     ;; Beneficiary address
  u1000000                       ;; Amount in microSTX
)
```

#### 3. Approve and Execute

```clarity
;; Each guardian approves
(contract-call? .safestacks-vault approve-vault-operation u0)

;; Execute when threshold is met
(contract-call? .safestacks-vault execute-vault-operation u0)
```

##  API Reference

### Public Functions

#### Vault Management
- `initialize-safestacks-vault(guardians, threshold)` - Initialize the vault with guardians and approval threshold
- `add-vault-guardian(new-guardian)` - Add a new guardian to the vault
- `set-daily-withdrawal-limit(guardian, limit)` - Set daily spending limits

#### Vault Operations
- `propose-vault-operation(beneficiary, amount)` - Propose a new withdrawal
- `approve-vault-operation(operation-id)` - Approve a pending operation
- `execute-vault-operation(operation-id)` - Execute an approved operation

#### Secured Withdrawals
- `create-secured-withdrawal(beneficiary, amount, delay)` - Create time-delayed withdrawal
- `secure-withdrawal(operation-id)` - Mark withdrawal as secured
- `execute-secured-withdrawal(operation-id)` - Execute after delay period

### Read-Only Functions
- `get-vault-guardians()` - Returns list of current guardians
- `get-security-threshold()` - Returns current approval threshold
- `is-safestacks-guardian(account)` - Check if address is a guardian
- `get-vault-operation(operation-id)` - Get details of specific operation
- `get-secured-withdrawal(operation-id)` - Get secured withdrawal details

##  Security Model

SafeStacks implements a multi-layered security approach:

### Guardian System
- **Multi-signature Requirements**: All operations require multiple guardian approvals
- **Threshold Flexibility**: Configure the minimum number of approvals needed
- **Guardian Verification**: Only authorized guardians can propose or approve operations

### Time-Based Security
- **Secured Withdrawals**: Large or sensitive withdrawals can be time-locked
- **Block Height Tracking**: Uses blockchain time for reliable delay mechanisms
- **Cooling-off Periods**: Prevent immediate execution of high-value operations

### Spending Controls
- **Daily Limits**: Enforce daily withdrawal limits per guardian
- **Usage Tracking**: Monitor and limit daily spending activities
- **Automatic Reset**: Daily limits reset based on blockchain time

##  Testing

The project includes comprehensive test coverage:

```bash
# Run all tests
clarinet test

# Run specific test file
clarinet test tests/safestacks-vault_test.ts

# Generate coverage report
clarinet test --coverage
```

### Test Coverage
-  Vault initialization and guardian management
-  Multi-signature operation flows
-  Time-delayed withdrawal mechanisms
-  Daily spending limit enforcement
-  Error handling and edge cases

##  Contributing

We welcome contributions to SafeStacks! Please see our [Contributing Guide](CONTRIBUTING.md) for details.

### Development Workflow
1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing-feature`)
3. Make your changes and add tests
4. Run the test suite (`clarinet test`)
5. Commit your changes (`git commit -m 'Add amazing feature'`)
6. Push to the branch (`git push origin feature/amazing-feature`)
7. Open a Pull Request

##  Roadmap

### Phase 1 - Core Features 
- [x] Multi-signature vault operations
- [x] Guardian management system
- [x] Basic security thresholds

### Phase 2 - Enhanced Security 
- [x] Time-delayed withdrawals
- [x] Daily spending limits
- [ ] Emergency recovery mechanisms
- [ ] Guardian rotation policies

### Phase 3 - Advanced Features
- [ ] Integration with hardware wallets
- [ ] Mobile guardian app
- [ ] Automated security monitoring
- [ ] Cross-chain compatibility

##  Important Notes

### Security Considerations
- Always use secure, well-tested guardian addresses
- Regularly review and update guardian lists
- Set appropriate security thresholds based on your needs
- Test all operations on testnet before mainnet deployment

### Gas Optimization
- Batch operations when possible to reduce transaction fees
- Consider guardian approval patterns to minimize blockchain interactions
- Use appropriate data structures for efficient storage

##  License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

##  Support

- **Documentation**: [docs.safestacks.io](https://docs.safestacks.io)
- **Discord**: [SafeStacks Community](https://discord.gg/safestacks)
- **Issues**: [GitHub Issues](https://github.com/your-org/safestacks/issues)
- **Email**: support@safestacks.io

##  Acknowledgments

- Stacks Foundation for blockchain infrastructure
- Clarity language development team
- Security audit partners
- Community contributors and testers

---

** Built with security first principles for the Stacks ecosystem**