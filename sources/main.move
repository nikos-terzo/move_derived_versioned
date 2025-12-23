module derived_versioned::main {
    use derived_versioned::{data_v0::{Self as data, Data}, versioned::{Self, Versioned}};
    use std::type_name;

    const VERSION: u64 = 0;
    const FIELD_NAME: vector<u8> = b"data";

    public struct MyStruct has key, store {
        id: UID,
        data: Versioned,
    }

    public fun new<T: store>(data: T, ctx: &mut TxContext): MyStruct {
        let mut id = object::new(ctx);
        assert!(type_name::with_defining_ids<T>() == type_name::with_defining_ids<Data>());
        let data = versioned::create(&mut id, FIELD_NAME, VERSION, data);
        data::other_data_function(); // Just showing that we do not need to cary _v0 in our contract
        MyStruct {
            id,
            data,
        }
    }
}

module derived_versioned::data_v0 {
    public struct Data has copy, drop, store {
        inner: u64,
    }

    public fun new(value: u64): Data {
        Data { inner: value }
    }

    public fun other_data_function() {}
}

module derived_versioned::data_v1 {
    public struct Data has copy, drop, store {
        inner: vector<u8>,
    }

    public fun new(value: vector<u8>): Data {
        Data { inner: value }
    }

    public fun other_data_function() {}
}

module derived_versioned::upgraded {
    // changed data_v0 -> data_v1
    use derived_versioned::{data_v1::{Self as data, Data}, versioned::{Self, Versioned}};
    use std::type_name;

    // changed VERSION from 0 to 1
    const VERSION: u64 = 1;
    const FIELD_NAME: vector<u8> = b"data";

    public struct MyStruct has key, store {
        id: UID,
        data: Versioned,
    }

    public fun new<T: store>(data: T, ctx: &mut TxContext): MyStruct {
        let mut id = object::new(ctx);
        assert!(type_name::with_defining_ids<T>() == type_name::with_defining_ids<Data>());
        let data = versioned::create(&mut id, FIELD_NAME, VERSION, data);
        data::other_data_function(); // Just showing that we do not need to cary _v0 in our contract
        MyStruct {
            id,
            data,
        }
    }

    // Added migration functions
    public fun migrate<OLD: store + drop, NEW: store>(self: &mut MyStruct, new: NEW) {
        assert!(type_name::with_defining_ids<NEW>() == type_name::with_defining_ids<Data>());
        let (_old, cap) = self.data.remove_value_for_upgrade<OLD>();
        self.data.upgrade(VERSION, new, cap);
    }

    public fun migrate_no_drop<OLD: store, NEW: store>(self: &mut MyStruct, new: NEW): OLD {
        assert!(type_name::with_defining_ids<NEW>() == type_name::with_defining_ids<Data>());
        let (old, cap) = self.data.remove_value_for_upgrade<OLD>();
        self.data.upgrade(VERSION, new, cap);
        old
    }
}
