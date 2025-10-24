# LogisLink 🚚

A decentralized supply chain tracking solution built on Stacks, providing end-to-end cargo visibility and authenticity verification backed by Bitcoin's immutable security.

## Overview

LogisLink enables businesses and consumers to track cargo throughout the entire logistics journey. Every timeline entry is permanently recorded on-chain and secured by Bitcoin, creating an unalterable record of custody and movement.

## Features

- **Cargo Registration**: Creators can register cargo with complete origin and target information
- **State Tracking**: Update cargo state and coordinates at every checkpoint
- **Handler Transfers**: Securely transfer cargo between logistics handlers
- **Immutable Timeline**: Complete audit trail of every cargo movement
- **Partner Management**: Creators can designate trusted partners to manage cargo
- **Bitcoin-Backed**: All records secured through Bitcoin finality via Stacks

## Smart Contract Functions

### Public Functions

#### `register-cargo`
Register new cargo in the tracking system.
```clarity
(register-cargo "Cargo Description" "Origin Address" "Target Address")
```

#### `modify-cargo-state`
Update cargo state and add a timeline entry.
```clarity
(modify-cargo-state cargo-id new-state "Coordinates" "Comment")
```

State codes:
- `0` - Created
- `1` - Moving
- `2` - Completed
- `3` - Validated

#### `transfer-cargo`
Transfer cargo to another handler.
```clarity
(transfer-cargo cargo-id new-handler-principal "Coordinates" "Transfer comment")
```

#### `add-trusted-partner`
Designate a trusted partner.
```clarity
(add-trusted-partner partner-principal)
```

#### `remove-trusted-partner`
Remove partner trust designation.
```clarity
(remove-trusted-partner partner-principal)
```

### Read-Only Functions

#### `fetch-cargo`
Retrieve cargo information.
```clarity
(fetch-cargo cargo-id)
```

#### `fetch-entry`
Get specific timeline entry details.
```clarity
(fetch-entry cargo-id entry-number)
```

#### `fetch-entry-count`
Get total number of timeline entries for cargo.
```clarity
(fetch-entry-count cargo-id)
```

#### `check-partner-trust`
Check if an address is a trusted partner.
```clarity
(check-partner-trust partner-principal creator-principal)
```

## Use Cases

- **Freight Forwarding**: Track containers across ocean, air, and ground routes
- **Cold Chain Logistics**: Monitor temperature-sensitive cargo with compliance records
- **Express Delivery**: Provide real-time updates for time-critical shipments
- **Import/Export**: Track cargo through customs and international borders
- **Warehouse Distribution**: Monitor inventory movements within distribution networks

## Architecture

```
Creator → Handler A → Warehouse → Handler B → Destination
    ↓         ↓          ↓           ↓            ↓
[Register] [Transfer] [Modify]  [Transfer]  [Validate]
    ↓         ↓          ↓           ↓            ↓
         ← Stacks Blockchain (Clarity) ←
                     ↓
           Bitcoin (Security Anchor)
```

## Getting Started

### Prerequisites
- Stacks Wallet (Hiro Wallet, Xverse, or Leather)
- STX tokens for transaction fees
- Clarinet for local development (optional)

### Example Usage

```clarity
;; 1. Creator registers cargo
(contract-call? .logislink register-cargo 
    "Industrial Machinery - PO #54321" 
    "Manufacturing Plant - Detroit, USA" 
    "Factory - Mumbai, India")
;; Returns: (ok u0) - cargo ID

;; 2. Modify state when loaded
(contract-call? .logislink modify-cargo-state 
    u0 
    u1 
    "Port of Detroit" 
    "Loaded onto container ship")

;; 3. Transfer to shipping line
(contract-call? .logislink transfer-cargo 
    u0 
    'ST1SHIPPING... 
    "Atlantic Ocean - En Route" 
    "Transferred to international carrier")

;; 4. Query cargo details
(contract-call? .logislink fetch-cargo u0)
```

## Roadmap

- [x] **Phase 1**: Core smart contract deployment
- [ ] **Phase 2**: Web-based tracking portal
- [ ] **Phase 3**: Mobile application for handlers
- [ ] **Phase 4**: API for enterprise resource planning (ERP) integration
- [ ] **Phase 5**: GPS and IoT sensor connectivity
- [ ] **Phase 6**: Machine learning for route optimization

## Contributing

Contributions from the community are welcome! 

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/innovative-feature`)
3. Commit your changes (`git commit -m 'Add innovative feature'`)
4. Push to the branch (`git push origin feature/innovative-feature`)
5. Open a Pull Request
