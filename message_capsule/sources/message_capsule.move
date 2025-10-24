#[allow(duplicate_alias)]

module message_capsule::message_capsule {

    use sui::tx_context::TxContext;
    use sui::object::{Self, UID};
    use sui::transfer;
    use sui::event;

    /// Struct representing a one-time message capsule
    public struct MessageCapsule has key, store {
        id: UID,
        sender: address,
        recipient: address,
        walrus_cid: vector<u8>,
        is_read: bool,
    }

    /// Event emitted when a message is read
    public struct MessageRead has copy, drop {
        sender: address,
        recipient: address,
    }

    /// Create a new message capsule for a recipient with Walrus CID
    public entry fun create_capsule(
        recipient: address,
        walrus_cid: vector<u8>,
        ctx: &mut TxContext
    ) {
        let capsule = MessageCapsule {
            id: object::new(ctx),
            sender: ctx.sender(),
            recipient,
            walrus_cid,
            is_read: false,
        };
        transfer::transfer(capsule, recipient);
    }

   /// Read a capsule and mark it as read (deletes after reading)
    public entry fun read_capsule(
        capsule: MessageCapsule,
        _ctx: &mut TxContext
    ) {
        assert!(!capsule.is_read, 0);
        
        let MessageCapsule { id, sender, recipient, walrus_cid: _, is_read: _ } = capsule;
        
        event::emit(MessageRead { sender, recipient });
        object::delete(id);
    }
}
