import { SuiClient, getFullnodeUrl } from '@mysten/sui/client';
import { Transaction } from '@mysten/sui/transactions';
import { Ed25519Keypair } from '@mysten/sui/keypairs/ed25519';
// import type { SuiTransactionBlockResponse, SuiObjectResponse } from '@mysten/sui/client';

// Assuming networkConfig.ts and suiClient.ts are set up elsewhere
// import { networkConfig } from '../networkConfig';
// import { suiClient } from '../suiClient';

// Placeholder for SuiClient setup - replace with actual client initialization
const suiClient = new SuiClient({
  url: getFullnodeUrl('testnet'), // Or your preferred network
});

// Placeholder for a signer - in a real app, this would come from wallet adapter
// For demonstration, we'll use a dummy keypair.
// IMPORTANT: NEVER expose private keys in production code.
const dummyKeypair = Ed25519Keypair.generate();

// Define your package and module names
const PACKAGE_ID = '0xYOUR_PACKAGE_ID'; // Replace with your deployed package ID
const MODULE_NAME = 'capsule'; // Replace with your module name

/**
 * Creates a new capsule with a message for a given recipient address.
 * @param recipientAddress The Sui address of the recipient.
 * @param message The message content to send.
 * @returns A promise that resolves with the transaction response.
 */
export async function createCapsule(recipientAddress: string, message: string): Promise<any> {
  const tx = new Transaction();

  tx.moveCall({
    target: `${PACKAGE_ID}::${MODULE_NAME}::create_capsule`,
    arguments: [
      tx.pure(new TextEncoder().encode(recipientAddress)),
      tx.pure(new TextEncoder().encode(message)),
    ],
  });

  try {
    const result = await dummyKeypair.signAndExecuteTransaction({
      transaction: tx,
      client: suiClient,
    });
    console.log('Capsule created successfully:', result);
    return result;
  } catch (error) {
    console.error('Error creating capsule:', error);
    throw error;
  }
}

/**
 * Reads a capsule message for the current user.
 * This function assumes a mechanism for one-time reading,
 * which would typically be handled by the smart contract logic
 * (e.g., marking the capsule as read or deleting it after retrieval).
 * @returns A promise that resolves with the message content or null if not found/already read.
 */
export async function viewCapsule(): Promise<string | null> {
  // TODO: Replace with actual user address from wallet
  const address = "0xUSER_ADDRESS_PLACEHOLDER"; // Get current user's address

  const tx = new Transaction();
  
  tx.moveCall({
    target: `${PACKAGE_ID}::${MODULE_NAME}::view_capsule`,
    arguments: [
      tx.pure(new TextEncoder().encode(address)),
    ],
  });

  try {
    // For viewing, we might not need to execute a transaction that modifies state,
    // but rather query for data. If the smart contract requires a transaction
    // to mark as read, then we execute it.
    // If it's a pure read, use suiClient.getDynamicFields or suiClient.getObject.
    // For this example, we'll assume a transaction is needed to mark as read.

    const result = await dummyKeypair.signAndExecuteTransaction({
      transaction: tx,
      client: suiClient,
    });

    console.log('View capsule transaction result:', result);

    // Parse the result to find the message. This part is highly dependent
    // on your smart contract's event structure or object changes.
// Example: Extracting message from an event
    const typedResult = result as any; // Type assertion to handle response structure
    const messageEvent = typedResult.events?.find(
      (event: any) => // Added type annotation for event
        event.type.includes(`${PACKAGE_ID}::${MODULE_NAME}::CapsuleViewed`) // Assuming an event named CapsuleViewed
    );

    if (messageEvent && 'data' in messageEvent && messageEvent.data.message) {
      return messageEvent.data.message as string; // Adjust based on your event structure
    } else {
      console.log('No new capsule found or already read.');
      return null;
    }

  } catch (error) {
    console.error('Error viewing capsule:', error);
    // Handle cases where no capsule is available or already read
    return null;
  }
}

// Example of how you might fetch an object directly if the smart contract
// doesn't require a transaction to mark as read, but rather a query.
// This would be used if 'view_capsule' was a read-only query function in your contract.
export async function getInboxMessage(inboxObjectId: string): Promise<string | null> {
  try {
    const objectResponse = await suiClient.getObject({
      id: inboxObjectId,
      options: {
        showContent: true,
      },
    });

if (objectResponse.data?.content && 'fields' in objectResponse.data.content) {
  const fields = objectResponse.data.content.fields as Record<string, any>;
  const message = fields.message;
  const isRead = fields.isRead;

  if (message && !isRead) {
    // Here you would typically update the object to mark it as read,
    // or this function would be part of a larger transaction that does so.
    // For a true one-time read, the smart contract should handle this.
    console.log('Retrieved message:', message);
    return message;
  } else {
    console.log('Message already read or not available.');
    return null;
  }
}
return null;
  } catch (error) {
    console.error('Error fetching inbox message:', error);
    return null;
  }
}
