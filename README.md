# ⚡ Hydropower Credit Marketplace

Welcome to the decentralized marketplace for hydropower credits on the Stacks blockchain! This project connects hydropower producers directly with industrial buyers, enabling transparent trading of clean energy credits to promote sustainability and reduce reliance on intermediaries. By leveraging blockchain, it ensures verifiable, tamper-proof records of energy production and credit ownership, solving real-world issues like fraud in carbon credits, high transaction fees, and lack of traceability in renewable energy markets.

## ✨ Features

🌊 Producers can mint credits based on verified hydropower generation  
💼 Buyers can browse, purchase, and retire credits for compliance or offsetting  
🔒 Immutable ledger for credit provenance and ownership history  
📈 Real-time marketplace with bidding and direct sales  
✅ Automated verification of credit authenticity  
🚀 Low-cost, peer-to-peer transactions without middlemen  
📊 Governance for community-driven updates and dispute resolution  
🛡️ Secure escrow for safe trades  

## 🛠 How It Works

**For Hydropower Producers**  
- Verify your identity and production facilities via the UserRegistry contract.  
- Submit proof of energy generation (e.g., via oracle feeds) to the CreditMinting contract to mint hydropower credits as fungible tokens.  
- List your credits on the Marketplace contract with a price or auction them.  
- Once sold, credits are transferred securely via the Escrow contract, and you receive payment in STX or stable tokens.  

**For Industrial Buyers**  
- Register as a buyer through the UserRegistry contract.  
- Browse available credits using the Marketplace contract and place bids or buy directly.  
- Use the Verification contract to confirm the credit's origin and validity.  
- After purchase, retire credits via the Retirement contract to claim them for your sustainability reports—preventing double-counting.  

**For Verifiers and Regulators**  
- Query the Provenance contract to trace a credit's full history from minting to retirement.  
- Participate in governance votes through the Governance contract to propose system improvements.  

That's it! A seamless, blockchain-powered ecosystem for clean energy trading.

## 📜 Smart Contracts

This project is built using Clarity on the Stacks blockchain and consists of 8 smart contracts for modularity and security:  

1. **UserRegistry.clar**: Handles registration and verification of producers and buyers, storing profiles and KYC-like data on-chain.  
2. **CreditToken.clar**: Implements a SIP-10 fungible token standard for representing hydropower credits.  
3. **CreditMinting.clar**: Allows verified producers to mint new credits based on oracle-submitted production data.  
4. **Marketplace.clar**: Manages listings, bids, auctions, and direct sales of credits.  
5. **Escrow.clar**: Secures transactions by holding funds and credits until conditions are met.  
6. **Verification.clar**: Provides functions to verify credit authenticity, including checks against minting records.  
7. **Retirement.clar**: Enables buyers to retire credits, marking them as used and removing them from circulation.  
8. **Governance.clar**: Facilitates DAO-style voting for protocol upgrades, fee adjustments, and dispute resolution.  

These contracts interact seamlessly to create a robust, decentralized platform. Deploy them on Stacks for a trustless hydropower credit economy!