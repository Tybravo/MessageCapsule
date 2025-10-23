# SUI Message Capsule dApp

A lightweight decentralized messaging prototype built on the Sui blockchain.
Users can create and view “message capsules” — immutable, on-chain text capsules that can include off-chain references (e.g., Walrus storage URIs for media).


# 🧩 Project Overview

This dApp demonstrates:

Writing and deploying a custom Move smart contract on Sui testnet.

Using the Sui TypeScript SDK and JSON-RPC API for capsule creation and event querying.

Optional integration with Walrus decentralized storage to store extended message content.


# 📁 Project Structure
sui_message_capsule/
├── message_capsule/
│   └── sources/
│       └── message_capsule.move          # Move module for creating message capsules
│   └── tests/
│       └── message_capsule_tests.move    # Move test module for testing move function and implementations message capsules
│
├── typescript/
│   └── capsuleRpc.ts                     # JSON-RPC script for create/read capsule via TypeScript SDK
│
├── frontend/
│   ├── src/
│   │   ├── components/
│   │   │   ├── CreateCapsule.tsx         # Form to send new capsules
│   │   │   └── ViewCapsules.tsx          # List capsules by sender/recipient
│   │   ├── suiClient.ts                  # Sui SDK client setup
│   │   └── walrus.ts                     # Optional Walrus integration helper
│   └── package.json
│
└── README.md


# ⚙️ Setup Instructions
# 1️⃣ Prerequisites

Sui CLI

Node.js v18+

pnpm
 or npm

Walrus CLI (optional, for uploading files)


# 2️⃣ Configure Sui Network

Ensure you are on testnet:

sui client switch --env testnet


Check your active address:

sui client active-address


# 🚀 Deploy the Move Module

From the move/ directory:

sui move build
sui client publish --gas-budget 100000000


Copy the package ID printed in the output — you’ll need it for your RPC and frontend integrations.

