# derived_versioned

A Sui Move pattern for versioned objects using derived UIDs.

## What it does

Wraps inner data in a `Versioned` container that:
- Stores values as dynamic fields keyed by version number
- Uses `derived_object::claim` for deterministic object IDs
- Supports safe upgrades via a hot-potato `VersionChangeCap`

## Usage

```move
// Create versioned data attached to a parent
let data = versioned::create(&mut parent_id, b"data", 0, my_value);

// Read current version
let val: &MyType = data.load_value();

// Upgrade to new version
let (old, cap) = data.remove_value_for_upgrade<OldType>();
data.upgrade(1, new_value, cap);
```

## Structure

- `versioned.move` - Core `Versioned` wrapper with create/load/upgrade/destroy
- `main.move` - Example usage with `data_v0`, `data_v1`, and migration patterns
