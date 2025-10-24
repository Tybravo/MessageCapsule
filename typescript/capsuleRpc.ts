import { SuiClient, getFullnodeUrl, Transaction, Ed25519Keypair, fromB64 } from "@mysten/sui";

// === CONFIGURATION ===
const client = new SuiClient({ url: getFullnodeUrl("testnet") });

// Replace with your published Move package ID
const PACKAGE_ID = "0x<your-package-id>";

// Replace with your Base64 private key (exported from your SUI CLI wallet)
const PRIVATE_KEY_B64 = "<your-base64-private-key>";
const keypair = Ed25519Keypair.fromSecretKey(fromB64(PRIVATE_KEY_B64).slice(1)); // remove scheme byte

// === 1️⃣ CREATE CAPSULE ===
export async function createCapsule(recipient: string, walrusCid: string) {
    const tx = new Transaction();

    tx.moveCall({
        target: `${PACKAGE_ID}::message_capsule::create_capsule`,
        arguments: [
            tx.pure.address(recipient),
            tx.pure([...Buffer.from(walrusCid)]),
        ],
    });

    const result = await client.signAndExecuteTransaction({
        signer: keypair,
        transaction: tx,
        options: { showEffects: true, showEvents: true },
    });

    console.log("✅ Capsule Created!");
    console.log(result);
}

// === 2️⃣ READ CAPSULE ===
export async function readCapsule(capsuleObjectId: string) {
    const tx = new Transaction();

    tx.moveCall({
        target: `${PACKAGE_ID}::message_capsule::read_capsule`,
        arguments: [tx.object(capsuleObjectId)],
    });

    const result = await client.signAndExecuteTransaction({
        signer: keypair,
        transaction: tx,
        options: { showEffects: true, showEvents: true },
    });

    console.log("📖 Capsule Read & Deleted!");
    console.log(result);
}

// === SAMPLE TEST ===
(async () => {
    // Example: replace with a real recipient and walrus CID from upload
    const recipient = "0x<recipient-wallet-address>";
    const walrusCid = "Qm123abcFakeCidExample"; // Walrus upload CID

    // 1️⃣ Create capsule
    await createCapsule(recipient, walrusCid);

    // Later, once you know the object ID, you can read:
    // await readCapsule("0x<capsule-object-id>");
})();

