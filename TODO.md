# TODO List for Capsule RPC Implementation

- [ ] Create `app/frontend/src/rpc/capsuleRpc.ts` with necessary RPC functions.
- [ ] Implement wallet connection logic in `WalletStatus.tsx` or related components.
- [ ] Implement `CreateCapsule.tsx` to allow users to input a wallet address and message, and send it.
- [ ] Implement `ViewCapsule.tsx` to allow users to read a message one-time from the smart contract.
- [ ] Integrate `capsuleRpc.ts` functions into `CreateCapsule.tsx` and `ViewCapsule.tsx`.
- [ ] Ensure `suiClient.ts` and `networkConfig.ts` are correctly set up for Sui interactions.
- [ ] Test wallet connection, capsule creation, and capsule viewing functionalities.
- [ ] Verify the "one-time read" mechanism for viewing capsules.
