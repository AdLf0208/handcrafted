//! Pure furniture rules for Handcrafted (table slice 1, chair slice 2,
//! bench slice 3, dining-bench slice 4, corner-trim slice 5, pillar-trim
//! slice 6, desk slice 7, side-table slice 8, nightstand slice 9, shelf
//! slice 10, drawer slice 11, counter slice 12, cupboard slice 13, pot
//! slice 14).
//!
//! Upstream (jar `handcrafted-neoforge-1.21.1-4.0.3`, `data/handcrafted/recipe/<wood>_table.json`,
//! `<wood>_chair.json`, `<wood>_bench.json`, `<wood>_dining_bench.json` and
//! `<wood>_corner_trim.json` and `<wood>_pillar_trim.json`, `<wood>_desk.json`,
//! `<wood>_side_table.json`, `<wood>_nightstand.json`, `<wood>_shelf.json`,
//! `<wood>_drawer.json`, `<wood>_counter.json`, `<wood>_cupboard.json`):
//! every wood table is the shaped pattern `###` / `/ /` with `#` = that
//! wood's planks, `/` = stick, yielding 2 tables; every wood chair is
//! `- ` / `##` / `//` with `-` = that wood's slab, `#` = planks, `/` = stick,
//! yielding 2 chairs; every wood bench is `###` / `---` / `# #` with `#` =
//! planks, `-` = slab, yielding 2 benches; every wood dining bench is
//! `---` / `# #`, yielding 2 dining benches; every wood corner trim is
//! `#  ` / `#  ` / `###` (planks only), yielding 4 corner trims; every wood
//! pillar trim is `#` / `#` / `#`, yielding 4 pillar trims; every wood
//! nightstand is `###` / `#/#` with `#` = planks, `/` = chest tag, yielding 2
//! nightstands; every wood drawer is `#/#` / `---` / `---` with `#` = planks,
//! `-` = slab, `/` = chest tag, yielding 2 drawers; every wood counter is
//! `@@@` / `#/#` with `@` = calcite, `#` = planks, `/` = chest tag, yielding
//! 3 counters; every wood cupboard is `###` / `#/#` / `###` with `#` =
//! planks, `/` = chest tag, yielding 3 cupboards.
//! These rules are stated here so the content generator and the unit tests
//! share one source of truth.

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

/// Chairs yielded by one craft (upstream `result.count`).
pub const CHAIR_COUNT: u32 = 2;

/// The chair shaped pattern rows, top to bottom (`-` slab, `#` planks, `/` stick).
pub const CHAIR_PATTERN: [&str; 3] = ["- ", "##", "//"];

/// Registry id of a wood's chair, e.g. `handcrafted:oak_chair`.
pub fn chair_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_chair"))
}

/// Vanilla slab the chair recipe binds for this wood, e.g. `minecraft:oak_slab`.
pub fn slab_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("minecraft:{wood}_slab"))
}

/// Benches yielded by one craft (upstream `result.count`).
pub const BENCH_COUNT: u32 = 2;

/// The bench shaped pattern rows, top to bottom (`#` planks, `-` slab).
pub const BENCH_PATTERN: [&str; 3] = ["###", "---", "# #"];

/// Registry id of a wood's bench, e.g. `handcrafted:oak_bench`.
pub fn bench_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_bench"))
}

/// Dining benches yielded by one craft (upstream `result.count`).
pub const DINING_BENCH_COUNT: u32 = 2;

/// The dining-bench shaped pattern rows, top to bottom (`-` slab, `#` planks).
pub const DINING_BENCH_PATTERN: [&str; 2] = ["---", "# #"];

/// Registry id of a wood's dining bench, e.g. `handcrafted:oak_dining_bench`.
pub fn dining_bench_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_dining_bench"))
}

/// Corner trims yielded by one craft (upstream `result.count`).
pub const CORNER_TRIM_COUNT: u32 = 4;

/// The corner-trim shaped pattern rows, top to bottom (`#` planks).
pub const CORNER_TRIM_PATTERN: [&str; 3] = ["#  ", "#  ", "###"];

/// Registry id of a wood's corner trim, e.g. `handcrafted:oak_corner_trim`.
pub fn corner_trim_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_corner_trim"))
}

/// Pillar trims yielded by one craft (upstream `result.count`).
pub const PILLAR_TRIM_COUNT: u32 = 4;

/// The pillar-trim shaped pattern rows, top to bottom (`#` planks).
pub const PILLAR_TRIM_PATTERN: [&str; 3] = ["#", "#", "#"];

/// Registry id of a wood's pillar trim, e.g. `handcrafted:oak_pillar_trim`.
pub fn pillar_trim_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_pillar_trim"))
}

/// Desks yielded by one craft (upstream `result.count`).
pub const DESK_COUNT: u32 = 2;

/// The desk shaped pattern rows, top to bottom (`-` slab, `#` planks, `/` chest tag).
pub const DESK_PATTERN: [&str; 2] = ["---", "#/#"];

/// Registry id of a wood's desk, e.g. `handcrafted:oak_desk`.
pub fn desk_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_desk"))
}

/// The chest item tag the desk recipe binds at its centre (jar
/// `data/handcrafted/tags/item/chests.json`: `minecraft:chest` plus an
/// optional `#c:chests` reference).
pub const CHESTS_TAG: &str = "handcrafted:chests";

/// Side tables yielded by one craft (upstream `result.count`).
pub const SIDE_TABLE_COUNT: u32 = 2;

/// The side-table shaped pattern rows, top to bottom (`-` slab, `#` planks,
/// `/` chest tag).
pub const SIDE_TABLE_PATTERN: [&str; 3] = ["---", "#/#", "# #"];

/// Registry id of a wood's side table, e.g. `handcrafted:oak_side_table`.
pub fn side_table_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_side_table"))
}

/// Nightstands yielded by one craft (upstream `result.count`).
pub const NIGHTSTAND_COUNT: u32 = 2;

/// The nightstand shaped pattern rows, top to bottom (`#` planks, `/` chest
/// tag).
pub const NIGHTSTAND_PATTERN: [&str; 2] = ["###", "#/#"];

/// Registry id of a wood's nightstand, e.g. `handcrafted:oak_nightstand`.
pub fn nightstand_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_nightstand"))
}

/// Shelves yielded by one craft (upstream `result.count`).
pub const SHELF_COUNT: u32 = 2;

/// The shelf shaped pattern rows, top to bottom (`-` slab, `#` planks,
/// `/` chest tag).
pub const SHELF_PATTERN: [&str; 3] = ["---", "#/#", "---"];

/// Registry id of a wood's shelf, e.g. `handcrafted:oak_shelf`.
pub fn shelf_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_shelf"))
}

/// Drawers yielded by one craft (upstream `result.count`).
pub const DRAWER_COUNT: u32 = 2;

/// The drawer shaped pattern rows, top to bottom (`#` planks, `-` slab,
/// `/` chest tag).
pub const DRAWER_PATTERN: [&str; 3] = ["#/#", "---", "---"];

/// Registry id of a wood's drawer, e.g. `handcrafted:oak_drawer`.
pub fn drawer_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_drawer"))
}

/// Counters yielded by one craft (upstream `result.count`).
pub const COUNTER_COUNT: u32 = 3;

/// The counter shaped pattern rows, top to bottom (`@` calcite, `#` planks,
/// `/` chest tag).
pub const COUNTER_PATTERN: [&str; 2] = ["@@@", "#/#"];

/// The stone the counter recipe binds in its top row (upstream `@`).
pub const COUNTER_MATERIAL: &str = "minecraft:calcite";

/// Registry id of a wood's counter, e.g. `handcrafted:oak_counter`.
pub fn counter_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_counter"))
}

/// Cupboards yielded by one craft (upstream `result.count`).
pub const CUPBOARD_COUNT: u32 = 3;

/// The cupboard shaped pattern rows, top to bottom (`#` planks, `/` chest
/// tag).
pub const CUPBOARD_PATTERN: [&str; 3] = ["###", "#/#", "###"];

/// Registry id of a wood's cupboard, e.g. `handcrafted:oak_cupboard`.
pub fn cupboard_id(wood: &str) -> Result<String, WoodError> {
    check_wood(wood)?;
    Ok(format!("handcrafted:{wood}_cupboard"))
}

/// Pot sizes upstream ships (jar blockstates: one variant each).
pub const POT_SIZES: &[&str] = &["thin", "medium", "wide", "thick"];

/// Pot finishes upstream ships: the terracotta base plus three upgrades.
pub const POT_MATERIALS: &[&str] = &["terracotta", "white_glazed", "blue_glazed", "golden"];

/// The base pot material (`#` in the shaped patterns).
pub const POT_BASE_MATERIAL: &str = "minecraft:terracotta";

/// Terracotta pots yielded by one shaped craft (upstream `result.count`).
pub const POT_BASE_COUNT: u32 = 3;

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum PotError {
    UnknownMaterial(String),
    UnknownSize(String),
}

impl std::fmt::Display for PotError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            PotError::UnknownMaterial(m) => write!(f, "unknown pot material '{m}'"),
            PotError::UnknownSize(s) => write!(f, "unknown pot size '{s}'"),
        }
    }
}

impl std::error::Error for PotError {}

fn check_pot(material: &str, size: &str) -> Result<(), PotError> {
    if !POT_MATERIALS.contains(&material) {
        return Err(PotError::UnknownMaterial(material.to_string()));
    }
    if !POT_SIZES.contains(&size) {
        return Err(PotError::UnknownSize(size.to_string()));
    }
    Ok(())
}

/// Registry id of a pot, e.g. `handcrafted:blue_glazed_medium_pot`.
pub fn pot_id(material: &str, size: &str) -> Result<String, PotError> {
    check_pot(material, size)?;
    Ok(format!("handcrafted:{material}_{size}_pot"))
}

/// The terracotta shaped pattern rows, top to bottom (`#` terracotta).
pub fn pot_base_pattern(size: &str) -> Result<&'static [&'static str], PotError> {
    check_pot("terracotta", size)?;
    Ok(match size {
        "thin" => &["##", "##"],
        "medium" => &["##", "##", "##"],
        "wide" => &["# #", "# #", " # "],
        _ => &["# #", "# #", "###"],
    })
}

/// The finish item a pot upgrades from the matching terracotta pot, or
/// `None` for terracotta itself (upstream shapeless recipes).
pub fn pot_upgrade_material(material: &str) -> Result<Option<&'static str>, PotError> {
    check_pot(material, "thin")?;
    Ok(match material {
        "terracotta" => None,
        "white_glazed" => Some("minecraft:white_glazed_terracotta"),
        "blue_glazed" => Some("minecraft:blue_glazed_terracotta"),
        _ => Some("minecraft:gold_block"),
    })
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn eleven_woods_each_have_a_shelf() {
        for w in WOODS {
            assert_eq!(shelf_id(w).unwrap(), format!("handcrafted:{w}_shelf"));
        }
    }

    #[test]
    fn oak_shelf_recipe_is_two_from_slabs_planks_and_chest_tag() {
        assert_eq!(shelf_id("oak").unwrap(), "handcrafted:oak_shelf");
        assert_eq!(SHELF_PATTERN, ["---", "#/#", "---"]);
        assert_eq!(SHELF_COUNT, 2);
    }

    #[test]
    fn eleven_woods_each_have_a_counter() {
        for w in WOODS {
            assert_eq!(counter_id(w).unwrap(), format!("handcrafted:{w}_counter"));
        }
    }

    #[test]
    fn oak_counter_recipe_is_three_from_calcite_planks_and_chest_tag() {
        assert_eq!(counter_id("oak").unwrap(), "handcrafted:oak_counter");
        assert_eq!(COUNTER_PATTERN, ["@@@", "#/#"]);
        assert_eq!(COUNTER_COUNT, 3);
        assert_eq!(COUNTER_MATERIAL, "minecraft:calcite");
    }

    #[test]
    fn eleven_woods_each_have_a_drawer() {
        for w in WOODS {
            assert_eq!(drawer_id(w).unwrap(), format!("handcrafted:{w}_drawer"));
        }
    }

    #[test]
    fn oak_drawer_recipe_is_two_from_planks_slabs_and_chest_tag() {
        assert_eq!(drawer_id("oak").unwrap(), "handcrafted:oak_drawer");
        assert_eq!(DRAWER_PATTERN, ["#/#", "---", "---"]);
        assert_eq!(DRAWER_COUNT, 2);
    }

    #[test]
    fn eleven_woods_each_have_a_cupboard() {
        for w in WOODS {
            assert_eq!(cupboard_id(w).unwrap(), format!("handcrafted:{w}_cupboard"));
        }
    }

    #[test]
    fn oak_cupboard_recipe_is_three_from_eight_planks_and_chest_tag() {
        assert_eq!(cupboard_id("oak").unwrap(), "handcrafted:oak_cupboard");
        assert_eq!(CUPBOARD_PATTERN, ["###", "#/#", "###"]);
        assert_eq!(CUPBOARD_COUNT, 3);
    }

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
    fn eleven_woods_each_have_a_chair() {
        for w in WOODS {
            assert_eq!(chair_id(w).unwrap(), format!("handcrafted:{w}_chair"));
            assert_eq!(slab_id(w).unwrap(), format!("minecraft:{w}_slab"));
        }
    }

    #[test]
    fn oak_chair_recipe_is_two_chairs_from_slab_planks_and_sticks() {
        assert_eq!(chair_id("oak").unwrap(), "handcrafted:oak_chair");
        assert_eq!(CHAIR_PATTERN, ["- ", "##", "//"]);
        assert_eq!(CHAIR_COUNT, 2);
    }

    #[test]
    fn eleven_woods_each_have_a_bench() {
        for w in WOODS {
            assert_eq!(bench_id(w).unwrap(), format!("handcrafted:{w}_bench"));
        }
    }

    #[test]
    fn oak_bench_recipe_is_two_benches_from_planks_and_slabs() {
        assert_eq!(bench_id("oak").unwrap(), "handcrafted:oak_bench");
        assert_eq!(BENCH_PATTERN, ["###", "---", "# #"]);
        assert_eq!(BENCH_COUNT, 2);
    }

    #[test]
    fn eleven_woods_each_have_a_dining_bench() {
        for w in WOODS {
            assert_eq!(
                dining_bench_id(w).unwrap(),
                format!("handcrafted:{w}_dining_bench")
            );
        }
    }

    #[test]
    fn oak_dining_bench_recipe_is_two_from_slabs_and_planks() {
        assert_eq!(
            dining_bench_id("oak").unwrap(),
            "handcrafted:oak_dining_bench"
        );
        assert_eq!(DINING_BENCH_PATTERN, ["---", "# #"]);
        assert_eq!(DINING_BENCH_COUNT, 2);
    }

    #[test]
    fn eleven_woods_each_have_a_corner_trim() {
        for w in WOODS {
            assert_eq!(
                corner_trim_id(w).unwrap(),
                format!("handcrafted:{w}_corner_trim")
            );
        }
    }

    #[test]
    fn oak_corner_trim_recipe_is_four_from_five_planks() {
        assert_eq!(
            corner_trim_id("oak").unwrap(),
            "handcrafted:oak_corner_trim"
        );
        assert_eq!(CORNER_TRIM_PATTERN, ["#  ", "#  ", "###"]);
        assert_eq!(CORNER_TRIM_COUNT, 4);
    }

    #[test]
    fn eleven_woods_each_have_a_pillar_trim() {
        for w in WOODS {
            assert_eq!(
                pillar_trim_id(w).unwrap(),
                format!("handcrafted:{w}_pillar_trim")
            );
        }
    }

    #[test]
    fn oak_pillar_trim_recipe_is_four_from_three_planks() {
        assert_eq!(
            pillar_trim_id("oak").unwrap(),
            "handcrafted:oak_pillar_trim"
        );
        assert_eq!(PILLAR_TRIM_PATTERN, ["#", "#", "#"]);
        assert_eq!(PILLAR_TRIM_COUNT, 4);
    }

    #[test]
    fn eleven_woods_each_have_a_desk() {
        for w in WOODS {
            assert_eq!(desk_id(w).unwrap(), format!("handcrafted:{w}_desk"));
        }
    }

    #[test]
    fn oak_desk_recipe_is_two_from_slabs_planks_and_chest_tag() {
        assert_eq!(desk_id("oak").unwrap(), "handcrafted:oak_desk");
        assert_eq!(DESK_PATTERN, ["---", "#/#"]);
        assert_eq!(DESK_COUNT, 2);
        assert_eq!(CHESTS_TAG, "handcrafted:chests");
    }

    #[test]
    fn eleven_woods_each_have_a_side_table() {
        for w in WOODS {
            assert_eq!(
                side_table_id(w).unwrap(),
                format!("handcrafted:{w}_side_table")
            );
        }
    }

    #[test]
    fn oak_side_table_recipe_is_two_from_slabs_planks_and_chest_tag() {
        assert_eq!(side_table_id("oak").unwrap(), "handcrafted:oak_side_table");
        assert_eq!(SIDE_TABLE_PATTERN, ["---", "#/#", "# #"]);
        assert_eq!(SIDE_TABLE_COUNT, 2);
    }

    #[test]
    fn eleven_woods_each_have_a_nightstand() {
        for w in WOODS {
            assert_eq!(
                nightstand_id(w).unwrap(),
                format!("handcrafted:{w}_nightstand")
            );
        }
    }

    #[test]
    fn oak_nightstand_recipe_is_two_from_planks_and_chest_tag() {
        assert_eq!(nightstand_id("oak").unwrap(), "handcrafted:oak_nightstand");
        assert_eq!(NIGHTSTAND_PATTERN, ["###", "#/#"]);
        assert_eq!(NIGHTSTAND_COUNT, 2);
    }

    #[test]
    fn sixteen_pots_across_four_materials_and_four_sizes() {
        assert_eq!(
            POT_MATERIALS,
            &["terracotta", "white_glazed", "blue_glazed", "golden"][..]
        );
        assert_eq!(POT_SIZES, &["thin", "medium", "wide", "thick"][..]);
        for m in POT_MATERIALS {
            for s in POT_SIZES {
                assert_eq!(pot_id(m, s).unwrap(), format!("handcrafted:{m}_{s}_pot"));
            }
        }
        assert!(pot_id("unobtanium", "thin").is_err());
        assert!(pot_id("terracotta", "huge").is_err());
    }

    #[test]
    fn terracotta_pot_recipes_are_three_from_the_jar_patterns() {
        assert_eq!(POT_BASE_MATERIAL, "minecraft:terracotta");
        assert_eq!(POT_BASE_COUNT, 3);
        assert_eq!(pot_base_pattern("thin").unwrap(), &["##", "##"][..]);
        assert_eq!(pot_base_pattern("medium").unwrap(), &["##", "##", "##"][..]);
        assert_eq!(
            pot_base_pattern("wide").unwrap(),
            &["# #", "# #", " # "][..]
        );
        assert_eq!(
            pot_base_pattern("thick").unwrap(),
            &["# #", "# #", "###"][..]
        );
    }

    #[test]
    fn every_non_terracotta_pot_upgrades_from_one_terracotta_pot() {
        assert_eq!(pot_upgrade_material("terracotta").unwrap(), None);
        assert_eq!(
            pot_upgrade_material("white_glazed").unwrap(),
            Some("minecraft:white_glazed_terracotta")
        );
        assert_eq!(
            pot_upgrade_material("blue_glazed").unwrap(),
            Some("minecraft:blue_glazed_terracotta")
        );
        assert_eq!(
            pot_upgrade_material("golden").unwrap(),
            Some("minecraft:gold_block")
        );
    }

    #[test]
    fn unknown_wood_is_refused() {
        assert_eq!(
            table_id("unobtanium"),
            Err(WoodError::UnknownWood("unobtanium".into()))
        );
        assert!(planks_id("pale_oak").is_err());
        assert!(planks_id("").is_err());
        assert!(chair_id("unobtanium").is_err());
        assert!(slab_id("pale_oak").is_err());
        assert!(bench_id("unobtanium").is_err());
        assert!(dining_bench_id("unobtanium").is_err());
        assert!(corner_trim_id("unobtanium").is_err());
        assert!(pillar_trim_id("unobtanium").is_err());
        assert!(desk_id("unobtanium").is_err());
        assert!(side_table_id("unobtanium").is_err());
        assert!(nightstand_id("unobtanium").is_err());
        assert!(shelf_id("unobtanium").is_err());
        assert!(drawer_id("unobtanium").is_err());
        assert!(counter_id("unobtanium").is_err());
        assert!(cupboard_id("unobtanium").is_err());
    }
}
