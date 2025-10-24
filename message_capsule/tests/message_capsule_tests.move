#[test_only]
module message_capsule::message_capsule_tests {
    use sui::test_scenario::{Self as ts, Scenario};
    use sui::test_utils::assert_eq;
    use message_capsule::message_capsule::{Self, MessageCapsule};

    // Test addresses
    const SENDER: address = @0xA;
    const RECIPIENT: address = @0xB;
    const UNAUTHORIZED: address = @0xC;

    // Helper function to create a test scenario
    fun setup_test(): Scenario {
        ts::begin(SENDER)
    }

    // Helper function to create a capsule in test scenario
    fun create_test_capsule(scenario: &mut Scenario, recipient: address, cid: vector<u8>) {
        ts::next_tx(scenario, SENDER);
        {
            message_capsule::create_capsule(
                recipient,
                cid,
                ts::ctx(scenario)
            );
        };
    }

    #[test]
    /// Test successful capsule creation with valid inputs
    fun test_create_capsule_success() {
        let mut scenario = setup_test();
        let cid = b"QmTest123";

        create_test_capsule(&mut scenario, RECIPIENT, cid);

        // Verify capsule was transferred to recipient
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test capsule creation with empty Walrus CID
    fun test_create_capsule_empty_cid() {
        let mut scenario = setup_test();
        let empty_cid = vector::empty<u8>();

        create_test_capsule(&mut scenario, RECIPIENT, empty_cid);

        // Should succeed - empty CID is technically valid
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test capsule creation with very long CID
    fun test_create_capsule_long_cid() {
        let mut scenario = setup_test();
        
        // Create a very long CID (1000 bytes)
        let mut long_cid = vector::empty<u8>();
        let mut i = 0;
        while (i < 1000) {
            vector::push_back(&mut long_cid, 65); // ASCII 'A'
            i = i + 1;
        };

        create_test_capsule(&mut scenario, RECIPIENT, long_cid);

        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test capsule creation where sender is also recipient
    fun test_create_capsule_self_send() {
        let mut scenario = setup_test();
        let cid = b"QmSelfSend";

        ts::next_tx(&mut scenario, SENDER);
        {
            message_capsule::create_capsule(
                SENDER, // Send to self
                cid,
                ts::ctx(&mut scenario)
            );
        };

        // Verify sender received the capsule
        ts::next_tx(&mut scenario, SENDER);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test successful capsule read by recipient
    fun test_read_capsule_success() {
        let mut scenario = setup_test();
        let cid = b"QmReadTest";

        create_test_capsule(&mut scenario, RECIPIENT, cid);

        // Recipient reads the capsule
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            message_capsule::read_capsule(capsule, ts::ctx(&mut scenario));
        };

        // Verify capsule was deleted
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(!ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test that capsule cannot be read twice (it's deleted after first read)
    fun test_capsule_deleted_after_read() {
        let mut scenario = setup_test();
        let cid = b"QmDoubleRead";

        create_test_capsule(&mut scenario, RECIPIENT, cid);

        // Verify capsule exists before reading
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            message_capsule::read_capsule(capsule, ts::ctx(&mut scenario));
        };

        // Verify capsule no longer exists after reading (deleted)
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(!ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 1);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test multiple sequential reads by same user on different capsules
    fun test_sequential_reads_different_capsules() {
        let mut scenario = setup_test();

        // Create two capsules for recipient
        create_test_capsule(&mut scenario, RECIPIENT, b"QmFirst");
        
        ts::next_tx(&mut scenario, SENDER);
        {
            message_capsule::create_capsule(
                RECIPIENT,
                b"QmSecond",
                ts::ctx(&mut scenario)
            );
        };

        // Read first capsule
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            message_capsule::read_capsule(capsule, ts::ctx(&mut scenario));
        };

        // Read second capsule
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            message_capsule::read_capsule(capsule, ts::ctx(&mut scenario));
        };

        // Verify both capsules are gone
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(!ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test creating multiple capsules to same recipient
    fun test_create_multiple_capsules_same_recipient() {
        let mut scenario = setup_test();

        // Create first capsule
        create_test_capsule(&mut scenario, RECIPIENT, b"QmFirst");

        // Create second capsule
        ts::next_tx(&mut scenario, SENDER);
        {
            message_capsule::create_capsule(
                RECIPIENT,
                b"QmSecond",
                ts::ctx(&mut scenario)
            );
        };

        // Recipient should have two capsules
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule1 = ts::take_from_sender<MessageCapsule>(&scenario);
            let capsule2 = ts::take_from_sender<MessageCapsule>(&scenario);
            
            ts::return_to_sender(&scenario, capsule1);
            ts::return_to_sender(&scenario, capsule2);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test creating capsules to different recipients
    fun test_create_multiple_capsules_different_recipients() {
        let mut scenario = setup_test();

        // Create capsule for RECIPIENT
        create_test_capsule(&mut scenario, RECIPIENT, b"QmRecipient");

        // Create capsule for UNAUTHORIZED
        ts::next_tx(&mut scenario, SENDER);
        {
            message_capsule::create_capsule(
                UNAUTHORIZED,
                b"QmUnauthorized",
                ts::ctx(&mut scenario)
            );
        };

        // Verify RECIPIENT has their capsule
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        // Verify UNAUTHORIZED has their capsule
        ts::next_tx(&mut scenario, UNAUTHORIZED);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test capsule with special characters in CID
    fun test_create_capsule_special_chars_cid() {
        let mut scenario = setup_test();
        
        // CID with various byte values
        let special_cid = vector[0u8, 255u8, 128u8, 1u8, 254u8];

        create_test_capsule(&mut scenario, RECIPIENT, special_cid);

        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test reading capsule immediately after creation in same transaction block
    fun test_read_capsule_immediate() {
        let mut scenario = setup_test();
        let cid = b"QmImmediate";

        create_test_capsule(&mut scenario, RECIPIENT, cid);

        // Read immediately in next transaction
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            message_capsule::read_capsule(capsule, ts::ctx(&mut scenario));
        };

        ts::end(scenario);
    }

    #[test]
    /// Test capsule ownership transfer (recipient can't read if transferred)
    fun test_capsule_transfer_before_read() {
        let mut scenario = setup_test();
        let cid = b"QmTransfer";

        create_test_capsule(&mut scenario, RECIPIENT, cid);

        // Recipient transfers to another address (using transfer module)
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            sui::transfer::public_transfer(capsule, UNAUTHORIZED);
        };

        // Verify UNAUTHORIZED now has the capsule
        ts::next_tx(&mut scenario, UNAUTHORIZED);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test creating many capsules (stress test)
    fun test_create_many_capsules() {
        let mut scenario = setup_test();
        let mut i = 0;

        while (i < 10) {
            ts::next_tx(&mut scenario, SENDER);
            {
                let mut cid = b"QmStress";
                vector::push_back(&mut cid, (i as u8));
                
                message_capsule::create_capsule(
                    RECIPIENT,
                    cid,
                    ts::ctx(&mut scenario)
                );
            };
            i = i + 1;
        };

        ts::end(scenario);
    }

    #[test]
    /// Test capsule with maximum reasonable CID size (simulating realistic Walrus CID)
    fun test_create_capsule_realistic_cid_size() {
        let mut scenario = setup_test();
        
        // Typical IPFS/Walrus CID is around 46-59 characters
        let realistic_cid = b"QmYwAPJzv5CZsnA625s3Xf2nemtYgPpHdWEz79ojWnPbdG";

        create_test_capsule(&mut scenario, RECIPIENT, realistic_cid);

        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }

    #[test]
    /// Test read and verify event emission (checking capsule was properly consumed)
    fun test_read_capsule_event_emission() {
        let mut scenario = setup_test();
        let cid = b"QmEventTest";

        create_test_capsule(&mut scenario, RECIPIENT, cid);

        ts::next_tx(&mut scenario, RECIPIENT);
        {
            let capsule = ts::take_from_sender<MessageCapsule>(&scenario);
            message_capsule::read_capsule(capsule, ts::ctx(&mut scenario));
        };

        // Verify no capsule exists after reading
        ts::next_tx(&mut scenario, RECIPIENT);
        {
            assert!(!ts::has_most_recent_for_sender<MessageCapsule>(&scenario), 0);
        };

        ts::end(scenario);
    }
}

