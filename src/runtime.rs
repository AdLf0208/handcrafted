//! Pure furniture rules for Handcrafted slice 1 (the table family).
//!
//! Upstream (jar `handcrafted-neoforge-1.21.1-4.0.3`, `data/handcrafted/recipe/<wood>_table.json`):
//! every wood table is the shaped pattern `###` / `/ /` with `#` = that wood's
//! planks, `/` = stick, and yields 2 tables. These rules are stated here so the
//! content generator and the unit tests share one source of truth.

/// All wood keys upstream ships a table for (11, verified in the jar census).
pub const WOODS: &[&str] = &[
    "acacia", "bamboo", "birch", "cherry", "crimson", "dark_oak", "jungle", "mangrove", "oak",
    "spruce", "warped",
];

/// Tables yielded by one craft (upstream `result.count`).
pub const TABLE_COUNT: u32 = 2;

/// The shaped pattern rows, top to bottom (`#` planks, `/` stick, space empty).
pub const TABLE_PATTERN: [&str; 2] = ["###", "/ /"];

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum WoodError {
    UnknownWood(String),
}

impl std::fmt::Display for WoodError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            WoodError::UnknownWood(w) => write!(f, "unknown wood '{w}'"),
        }
    }
}

impl std::error::Error for WoodError {}

fn check_wood(wood: &str) -> Result<(), WoodError> {
    if WOODS.contains(&wood) {
        Ok(())
    } else {
        Err(WoodError::UnknownWood(wood.to_string()))
    }
}

/// Registry id of a wood's table, e.g. `handcrafted:oak_table`.
pub fn table_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_table"))
}

/// Vanilla planks the recipe binds for this wood, e.g. `minecraft:oak_planks`.
pub fn planks_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("minecraft:{wood}_planks"))
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn eleven_woods_each_have_a_table() {
        assert_eq!(WOODS.len(), 11);
        for w in WOODS {
            assert_eq!(table_id(w).unwrap(), format!("handcrafted:{w}_table"));
            assert_eq!(planks_id(w).unwrap(), format!("minecraft:{w}_planks"));
        }
    }

    #[test]
    fn oak_table_recipe_is_two_tables_from_planks_and_sticks() {
        assert_eq!(table_id("oak").unwrap(), "handcrafted:oak_table");
        assert_eq!(TABLE_PATTERN, ["###", "/ /"]);
        assert_eq!(TABLE_COUNT, 2);
    }

    #[test]
    fn unknown_wood_is_refused() {
        assert_eq!(
            table_id("unobtanium"),
            Err(WoodError::UnknownWood("unobtanium".into()))
        );
        assert!(planks_id("pale_oak").is_err());
        assert!(planks_id("").is_err());
    }
}
