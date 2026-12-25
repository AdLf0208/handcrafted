//! Pure furniture rules for Handcrafted (table slice 1, chair slice 2,
//! bench slice 3, dining-bench slice 4, corner-trim slice 5, pillar-trim
//! slice 6, desk slice 7, side-table slice 8, nightstand slice 9, shelf
//! slice 10, drawer slice 11, counter slice 12, cupboard slice 13, pot
//! slice 14, stone-trim slice 15, trophy slice 16, crockery slice 17,
//! crockery pieces slice 18, the storage container slice 19, the storage open
//! state slice 21, the storage comparator slice 22, the crockery combo
//! comparator slice 23).
//!
//! Upstream (jar `handcrafted-neoforge-1.21.1-4.0.3`, `data/handcrafted/recipe/<wood>_table.json`,
//! `<wood>_chair.json`, `<wood>_bench.json`, `<wood>_dining_bench.json` and
//! `<wood>_corner_trim.json` and `<wood>_pillar_trim.json`, `<wood>_desk.json`,
//! `<wood>_side_table.json`, `<wood>_nightstand.json`, `<wood>_shelf.json`,
//! `<wood>_drawer.json`, `<wood>_counter.json`, `<wood>_cupboard.json`, the pot
//! recipes and the twelve stone materials' `_corner_trim`/`_pillar_trim`):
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

/// Stone materials upstream ships corner and pillar trims for (12, jar census).
pub const STONE_TRIM_MATERIALS: &[&str] = &[
    "andesite",
    "blackstone",
    "bricks",
    "calcite",
    "deepslate",
    "diorite",
    "dripstone",
    "granite",
    "quartz",
    "red_sandstone",
    "sandstone",
    "stone",
];

/// The vanilla block each stone trim material is crafted from (jar recipes:
/// the two non-identity names are `dripstone` -> dripstone block and
/// `quartz` -> quartz block).
pub const STONE_TRIM_MATERIAL_BLOCKS: &[(&str, &str)] = &[
    ("andesite", "minecraft:andesite"),
    ("blackstone", "minecraft:blackstone"),
    ("bricks", "minecraft:bricks"),
    ("calcite", "minecraft:calcite"),
    ("deepslate", "minecraft:deepslate"),
    ("diorite", "minecraft:diorite"),
    ("dripstone", "minecraft:dripstone_block"),
    ("granite", "minecraft:granite"),
    ("quartz", "minecraft:quartz_block"),
    ("red_sandstone", "minecraft:red_sandstone"),
    ("sandstone", "minecraft:sandstone"),
    ("stone", "minecraft:stone"),
];

/// Corner trims yielded by one stone craft (upstream `result.count`).
pub const STONE_CORNER_TRIM_COUNT: u32 = 4;

/// The stone corner-trim shaped pattern rows, top to bottom (`#` = the
/// material block).
pub const STONE_CORNER_TRIM_PATTERN: [&str; 3] = ["#  ", "#  ", "###"];

/// Pillar trims yielded by one stone craft (upstream `result.count`).
pub const STONE_PILLAR_TRIM_COUNT: u32 = 4;

/// The stone pillar-trim shaped pattern rows, top to bottom (`#` = the
/// material block).
pub const STONE_PILLAR_TRIM_PATTERN: [&str; 3] = ["#", "#", "#"];

/// The jar's item tag listing every corner trim.
pub const CORNER_TRIMS_TAG: &str = "handcrafted:corner_trims";

/// The jar's item tag listing every pillar trim.
pub const PILLAR_TRIMS_TAG: &str = "handcrafted:pillar_trims";

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum StoneTrimError {
    UnknownMaterial(String),
}

impl std::fmt::Display for StoneTrimError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            StoneTrimError::UnknownMaterial(m) => {
                write!(f, "unknown stone trim material '{m}'")
            }
        }
    }
}

impl std::error::Error for StoneTrimError {}

fn check_stone_material(material: &str) -> Result<(), StoneTrimError> {
    if STONE_TRIM_MATERIAL_BLOCKS
        .iter()
        .any(|(m, _)| *m == material)
    {
        Ok(())
    } else {
        Err(StoneTrimError::UnknownMaterial(material.to_string()))
    }
}

/// The vanilla block a stone trim material is crafted from, e.g.
/// `minecraft:dripstone_block` for `dripstone`.
pub fn stone_trim_material(material: &str) -> Result<&'static str, StoneTrimError> {
    check_stone_material(material)?;
    STONE_TRIM_MATERIAL_BLOCKS
        .iter()
        .find(|(m, _)| *m == material)
        .map(|(_, block)| *block)
        .ok_or_else(|| StoneTrimError::UnknownMaterial(material.to_string()))
}

/// Registry id of a stone material's corner trim, e.g.
/// `handcrafted:andesite_corner_trim`.
pub fn stone_corner_trim_id(material: &str) -> Result<String, StoneTrimError> {
    check_stone_material(material)?;
    Ok(format!("handcrafted:{material}_corner_trim"))
}

/// Registry id of a stone material's pillar trim, e.g.
/// `handcrafted:andesite_pillar_trim`.
pub fn stone_pillar_trim_id(material: &str) -> Result<String, StoneTrimError> {
    check_stone_material(material)?;
    Ok(format!("handcrafted:{material}_pillar_trim"))
}

/// Every trophy mob upstream ships (19, jar census:
/// `assets/handcrafted/blockstates/*_trophy.json`).
pub const TROPHY_MOBS: &[&str] = &[
    "bear",
    "blaze",
    "creeper",
    "evoker",
    "fox",
    "goat",
    "phantom",
    "pillager",
    "pufferfish",
    "salmon",
    "silverfish",
    "skeleton_horse",
    "skeleton",
    "spider",
    "tropical_fish",
    "vindicator",
    "witch",
    "wither_skeleton",
    "wolf",
];

/// Trophies yielded by one craft (upstream `result.count`).
pub const TROPHY_COUNT: u32 = 1;

/// The plaque shaped pattern rows, top to bottom (`#` frame, `/` centre):
/// the twelve wall trophies.
pub const TROPHY_PLAQUE_PATTERN: [&str; 3] = ["###", "#/#", "###"];

/// The statue shaped pattern rows, top to bottom (`#` stone, `/` centre):
/// the six statue trophies.
pub const TROPHY_STATUE_PATTERN: [&str; 3] = [" # ", "#/#", "# #"];

/// The hanging shaped pattern rows, top to bottom (`@` chain, `/` planks,
/// `#` centre): the phantom trophy.
pub const TROPHY_HANGING_PATTERN: [&str; 2] = ["@@@", "/#/"];

/// The two-block statue trophies (the jar's `statue_trophies` block tag).
pub const STATUE_TROPHIES: &[&str] = &[
    "creeper",
    "evoker",
    "pillager",
    "skeleton",
    "vindicator",
    "witch",
];

/// The ceiling-hanging trophy (the jar's `hanging_trophies` block tag).
pub const HANGING_TROPHIES: &[&str] = &["phantom"];

/// The jar's block tag listing every trophy.
pub const TROPHIES_TAG: &str = "handcrafted:trophies";

/// The jar's block tag for the twelve wall trophies.
pub const WALL_TROPHIES_TAG: &str = "handcrafted:wall_trophies";

/// The jar's block tag for the six statue trophies.
pub const STATUE_TROPHIES_TAG: &str = "handcrafted:statue_trophies";

/// The jar's block tag for the ceiling-hanging trophy.
pub const HANGING_TROPHIES_TAG: &str = "handcrafted:hanging_trophies";

/// The vanilla planks tag the plaque and hanging recipes bind.
pub const TROPHY_PLANKS_TAG: &str = "#minecraft:planks";

/// The stone the statue recipes bind.
pub const TROPHY_STONE: &str = "minecraft:stone";

/// The chain the phantom recipe binds (26.3 renamed 1.21.1's
/// `minecraft:chain` to `minecraft:iron_chain`).
pub const TROPHY_CHAIN: &str = "minecraft:iron_chain";

/// The mounting style of a trophy, from the jar's block tags.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum TrophyStyle {
    Wall,
    Statue,
    Hanging,
}

/// The centre item of every trophy recipe (upstream `/`, or `#` for the
/// phantom), as the jar declares it.
const TROPHY_CENTRES: &[(&str, &str)] = &[
    ("bear", "minecraft:cod"),
    ("blaze", "minecraft:blaze_rod"),
    ("creeper", "minecraft:creeper_head"),
    ("evoker", "minecraft:totem_of_undying"),
    ("fox", "minecraft:sweet_berries"),
    ("goat", "minecraft:goat_horn"),
    ("phantom", "minecraft:phantom_membrane"),
    ("pillager", "minecraft:crossbow"),
    ("pufferfish", "minecraft:pufferfish"),
    ("salmon", "minecraft:salmon"),
    ("silverfish", "minecraft:chiseled_stone_bricks"),
    ("skeleton_horse", "minecraft:saddle"),
    ("skeleton", "minecraft:skeleton_skull"),
    ("spider", "minecraft:spider_eye"),
    ("tropical_fish", "minecraft:tropical_fish"),
    ("vindicator", "minecraft:iron_axe"),
    ("witch", "minecraft:glass_bottle"),
    ("wither_skeleton", "minecraft:wither_skeleton_skull"),
    ("wolf", "minecraft:bone"),
];

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum TrophyError {
    UnknownTrophy(String),
}

impl std::fmt::Display for TrophyError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            TrophyError::UnknownTrophy(mob) => write!(f, "unknown trophy '{mob}'"),
        }
    }
}

impl std::error::Error for TrophyError {}

fn check_trophy(mob: &str) -> Result<(), TrophyError> {
    if TROPHY_MOBS.contains(&mob) {
        Ok(())
    } else {
        Err(TrophyError::UnknownTrophy(mob.to_string()))
    }
}

/// Registry id of a trophy, e.g. `handcrafted:creeper_trophy`.
pub fn trophy_id(mob: &str) -> Result<String, TrophyError> {
    check_trophy(mob)?;
    Ok(format!("handcrafted:{mob}_trophy"))
}

/// The mounting style of a trophy (the jar's three block tags).
pub fn trophy_style(mob: &str) -> Result<TrophyStyle, TrophyError> {
    check_trophy(mob)?;
    if STATUE_TROPHIES.contains(&mob) {
        Ok(TrophyStyle::Statue)
    } else if HANGING_TROPHIES.contains(&mob) {
        Ok(TrophyStyle::Hanging)
    } else {
        Ok(TrophyStyle::Wall)
    }
}

/// The shaped pattern rows of a trophy's recipe, top to bottom.
pub fn trophy_pattern(mob: &str) -> Result<&'static [&'static str], TrophyError> {
    Ok(match trophy_style(mob)? {
        TrophyStyle::Wall => &TROPHY_PLAQUE_PATTERN,
        TrophyStyle::Statue => &TROPHY_STATUE_PATTERN,
        TrophyStyle::Hanging => &TROPHY_HANGING_PATTERN,
    })
}

/// The ingredient table of a trophy's recipe, symbol to item or tag id.
pub fn trophy_recipe_keys(mob: &str) -> Result<Vec<(&'static str, &'static str)>, TrophyError> {
    let style = trophy_style(mob)?;
    let centre = TROPHY_CENTRES
        .iter()
        .find(|(m, _)| *m == mob)
        .map(|(_, item)| *item)
        .ok_or_else(|| TrophyError::UnknownTrophy(mob.to_string()))?;
    Ok(match style {
        TrophyStyle::Wall => vec![("#", TROPHY_PLANKS_TAG), ("/", centre)],
        TrophyStyle::Statue => vec![("#", TROPHY_STONE), ("/", centre)],
        TrophyStyle::Hanging => vec![("@", TROPHY_CHAIN), ("/", TROPHY_PLANKS_TAG), ("#", centre)],
    })
}

/// The five crockery finishes upstream ships (jar: one block per finish and
/// kind): `terracotta` is the shaped base, `wood` is the shaped slab base,
/// and the three dye finishes upgrade the terracotta pieces shapelessly.
pub const CROCKERY_COLOURS: &[&str] = &["terracotta", "white", "blue", "yellow", "wood"];

/// The three crockery shapes (jar: `bowl`, `cup`, `plate`).
pub const CROCKERY_KINDS: &[&str] = &["bowl", "cup", "plate"];

/// Crockery pieces yielded by one shaped base craft (upstream `result.count`).
pub const CROCKERY_COUNT: u32 = 3;

/// The jar's block and item tag listing every crockery block (20).
pub const CROCKERY_TAG: &str = "handcrafted:crockery";

/// The jar's block and item tag listing the five combos.
pub const CROCKERY_COMBOS_TAG: &str = "handcrafted:crockery_combos";

/// The terracotta the terracotta pieces are shaped from.
pub const CROCKERY_TERRACOTTA: &str = "minecraft:terracotta";

/// The vanilla slab tag the wooden pieces are shaped from.
pub const CROCKERY_WOODEN_SLABS: &str = "#minecraft:wooden_slabs";

/// The vanilla planks tag the wooden bowl binds under its slabs.
pub const CROCKERY_PLANKS: &str = "#minecraft:planks";

#[derive(Debug, Clone, PartialEq, Eq)]
pub enum CrockeryError {
    UnknownColour(String),
    UnknownKind(String),
}

impl std::fmt::Display for CrockeryError {
    fn fmt(&self, f: &mut std::fmt::Formatter<'_>) -> std::fmt::Result {
        match self {
            CrockeryError::UnknownColour(c) => write!(f, "unknown crockery finish '{c}'"),
            CrockeryError::UnknownKind(k) => write!(f, "unknown crockery kind '{k}'"),
        }
    }
}

impl std::error::Error for CrockeryError {}

fn check_crockery(colour: &str, kind: Option<&str>) -> Result<(), CrockeryError> {
    if !CROCKERY_COLOURS.contains(&colour) {
        return Err(CrockeryError::UnknownColour(colour.to_string()));
    }
    if let Some(kind) = kind
        && !CROCKERY_KINDS.contains(&kind)
    {
        return Err(CrockeryError::UnknownKind(kind.to_string()));
    }
    Ok(())
}

/// Registry id of a crockery piece, e.g. `handcrafted:white_bowl`.
pub fn crockery_id(colour: &str, kind: &str) -> Result<String, CrockeryError> {
    check_crockery(colour, Some(kind))?;
    Ok(format!("handcrafted:{colour}_{kind}"))
}

/// Registry id of a crockery combo, e.g. `handcrafted:wood_crockery_combo`.
pub fn crockery_combo_id(colour: &str) -> Result<String, CrockeryError> {
    check_crockery(colour, None)?;
    Ok(format!("handcrafted:{colour}_crockery_combo"))
}

/// The shaped pattern rows of a piece's base craft, top to bottom (`#` the
/// base material; the wooden bowl binds planks at `/`).
pub fn crockery_base_pattern(kind: &str) -> Result<&'static [&'static str], CrockeryError> {
    check_crockery("terracotta", Some(kind))?;
    Ok(match kind {
        "bowl" => &["# #", " # "],
        "cup" => &["#", "#"],
        _ => &["###"],
    })
}

/// The shaped base material of a finish: terracotta or the wooden-slabs tag,
/// `None` for the dye finishes (they are shapeless upgrades).
pub fn crockery_base_material(colour: &str) -> Result<Option<&'static str>, CrockeryError> {
    check_crockery(colour, None)?;
    Ok(match colour {
        "terracotta" => Some(CROCKERY_TERRACOTTA),
        "wood" => Some(CROCKERY_WOODEN_SLABS),
        _ => None,
    })
}

/// The dye item a finish's pieces upgrade with, `None` for the base finishes.
pub fn crockery_dye(colour: &str) -> Result<Option<&'static str>, CrockeryError> {
    check_crockery(colour, None)?;
    Ok(match colour {
        "white" => Some("minecraft:white_dye"),
        "blue" => Some("minecraft:blue_dye"),
        "yellow" => Some("minecraft:yellow_dye"),
        _ => None,
    })
}

/// What a click on a crockery combo does to its one display slot.
#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum ComboAction {
    /// The slot is empty and the hand holds an item: store one copy.
    Insert,
    /// The slot holds an item and the hand is empty: drop the stored one.
    Remove,
    /// Neither rule applies; the click is left to the game.
    Nothing,
}

/// The combo click rule (upstream `CrockeryComboBlock.useItemOn` then
/// `useWithoutItem`): a held item fills only an empty slot, and only an empty
/// hand takes the stored item out.
pub fn combo_action(slot_occupied: bool, hand_has_item: bool) -> ComboAction {
    match (slot_occupied, hand_has_item) {
        (false, true) => ComboAction::Insert,
        (true, false) => ComboAction::Remove,
        _ => ComboAction::Nothing,
    }
}

/// The largest stack of crockery pieces one block holds (upstream
/// `CrockeryBlock.PIECES`, an integer property 1..6).
pub const MAX_PIECES: u32 = 6;

/// The stack size after adding one more piece, or `None` at the cap
/// (upstream `canBeReplaced`: the same item in hand and `pieces < 6`).
pub fn pieces_next(pieces: u32) -> Option<u32> {
    (1..MAX_PIECES).contains(&pieces).then_some(pieces + 1)
}

/// The model suffix upstream names a stack size with
/// (`CrockeryBlock.piecesName`).
pub fn pieces_name(pieces: u32) -> Option<&'static str> {
    Some(match pieces {
        1 => "single",
        2 => "double",
        3 => "triple",
        4 => "quadruple",
        5 => "quintuple",
        6 => "sextuple",
        _ => return None,
    })
}

/// The seven storage-shaped families that share upstream's one
/// `ContainerBlockEntity` (the cupboard, desk, side table, nightstand, shelf,
/// drawer and counter blocks).
pub const STORAGE_FAMILIES: &[&str] = &[
    "desk",
    "side_table",
    "nightstand",
    "shelf",
    "drawer",
    "counter",
    "cupboard",
];

/// The slots of the shared container (upstream
/// `ContainerBlockEntity.getContainerSize`).
pub const STORAGE_SLOTS: usize = 27;

/// The vanilla menu the slots show through (upstream `ChestMenu.threeRows`,
/// the 9x3 chest menu).
pub const STORAGE_MENU: &str = "minecraft:generic_9x3";

/// Every storage-shaped block id: each family of [`STORAGE_FAMILIES`] in every
/// wood of [`WOODS`] (7 x 11 = 77).
pub fn storage_block_ids() -> Vec<String> {
    let mut ids = Vec::with_capacity(STORAGE_FAMILIES.len() * WOODS.len());
    for family in STORAGE_FAMILIES {
        for wood in WOODS {
            ids.push(format!("handcrafted:{wood}_{family}"));
        }
    }
    ids
}

/// Whether `id` is one of the storage-shaped blocks.
pub fn is_storage_block(id: &str) -> bool {
    storage_block_ids().iter().any(|known| known == id)
}

/// Where the shared container's 27 slots sit on the screen: the vanilla 9x3
/// chest grid, three rows of nine 18 GUI-pixel cells from (8, 18) - the
/// layout `ChestMenu.threeRows` draws.
pub fn storage_slot_positions() -> Vec<[f32; 2]> {
    (0..STORAGE_SLOTS)
        .map(|i| [8.0 + (i % 9) as f32 * 18.0, 18.0 + (i / 9) as f32 * 18.0])
        .collect()
}

/// The automation view of the shared storage container: the slots each of
/// the six faces reaches (down, up, north, south, west, east), the slots a
/// hopper may put into, and the slots it may take from. Upstream's
/// `ContainerBlockEntity` is a plain vanilla `Container` (a
/// `RandomizableContainerBlockEntity`), not a `WorldlyContainer`, so
/// `HopperBlockEntity` falls back to the whole container on every face.
pub fn storage_hopper_access() -> ([Vec<usize>; 6], Vec<usize>, Vec<usize>) {
    let all: Vec<usize> = (0..STORAGE_SLOTS).collect();
    (std::array::from_fn(|_| all.clone()), all.clone(), all)
}

/// The `open` state a storage block takes for a viewer-count change, as
/// vanilla's `ContainerOpenersCounter` drives a barrel's `open` property: the
/// first viewer opens it (`0 -> n`), the last close shuts it (`n -> 0`), and a
/// change among open viewers (`n -> m`, both non-zero) leaves it alone - a
/// second viewer keeps it open.
pub fn open_next(previous: u32, viewers: u32) -> Option<bool> {
    match (previous == 0, viewers == 0) {
        (true, false) => Some(true),
        (false, true) => Some(false),
        _ => None,
    }
}

/// The comparator signal of a container, as vanilla's
/// `AbstractContainerMenu.getRedstoneSignalFromContainer` (upstream
/// `CupboardBlock.getAnalogOutputSignal`): each stored stack fills
/// `count / max_stack` of its slot, the average over all `size` slots scales
/// to 0..14, and one more is added when anything is stored - so an empty
/// container is 0 and a full one 15. Slots are `(count, max_stack)`; a
/// non-positive max counts as 1, and the average is clamped at 1 like the
/// engine's own container signal (a mod may write a stack over its limit).
pub fn container_signal(slots: &[Option<(u32, u32)>], size: usize) -> i32 {
    let mut total = 0.0f32;
    for (count, max) in slots.iter().flatten() {
        total += *count as f32 / (*max).max(1) as f32;
    }
    total /= size.max(1) as f32;
    (total.min(1.0) * 14.0).floor() as i32 + i32::from(total > 0.0)
}

/// The one display slot of a crockery combo (upstream `CrockeryBlockEntity`
/// holds a single stack).
pub const COMBO_SLOTS: usize = 1;

/// The comparator signal of a combo's one display slot: vanilla's
/// `AbstractContainerMenu.getRedstoneSignalFromContainer` over one slot, so
/// one bowl in a 64 stack reads 1 and a full stack 15.
pub fn combo_signal(slot: Option<(u32, u32)>) -> i32 {
    container_signal(&[slot], COMBO_SLOTS)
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
    fn twelve_stone_materials_each_have_corner_and_pillar_trims() {
        assert_eq!(STONE_TRIM_MATERIALS.len(), 12);
        for m in STONE_TRIM_MATERIALS {
            assert_eq!(
                stone_corner_trim_id(m).unwrap(),
                format!("handcrafted:{m}_corner_trim")
            );
            assert_eq!(
                stone_pillar_trim_id(m).unwrap(),
                format!("handcrafted:{m}_pillar_trim")
            );
        }
        assert!(stone_corner_trim_id("unobtanium").is_err());
        assert!(stone_pillar_trim_id("").is_err());
    }

    #[test]
    fn stone_trim_recipes_are_four_from_the_jar_patterns() {
        assert_eq!(STONE_CORNER_TRIM_PATTERN, ["#  ", "#  ", "###"]);
        assert_eq!(STONE_CORNER_TRIM_COUNT, 4);
        assert_eq!(STONE_PILLAR_TRIM_PATTERN, ["#", "#", "#"]);
        assert_eq!(STONE_PILLAR_TRIM_COUNT, 4);
    }

    #[test]
    fn every_stone_material_resolves_its_block() {
        assert_eq!(
            stone_trim_material("andesite").unwrap(),
            "minecraft:andesite"
        );
        assert_eq!(
            stone_trim_material("dripstone").unwrap(),
            "minecraft:dripstone_block"
        );
        assert_eq!(
            stone_trim_material("quartz").unwrap(),
            "minecraft:quartz_block"
        );
        assert_eq!(stone_trim_material("bricks").unwrap(), "minecraft:bricks");
        assert_eq!(stone_trim_material("stone").unwrap(), "minecraft:stone");
        assert!(stone_trim_material("unobtanium").is_err());
    }

    #[test]
    fn trim_tags_are_the_jar_names() {
        assert_eq!(CORNER_TRIMS_TAG, "handcrafted:corner_trims");
        assert_eq!(PILLAR_TRIMS_TAG, "handcrafted:pillar_trims");
    }

    #[test]
    fn nineteen_trophies_each_have_an_id() {
        assert_eq!(TROPHY_MOBS.len(), 19);
        for m in TROPHY_MOBS {
            assert_eq!(trophy_id(m).unwrap(), format!("handcrafted:{m}_trophy"));
        }
        assert!(trophy_id("unobtanium").is_err());
    }

    #[test]
    fn trophy_styles_match_the_jar_tags() {
        assert_eq!(STATUE_TROPHIES.len(), 6);
        assert_eq!(HANGING_TROPHIES, &["phantom"][..]);
        assert_eq!(trophy_style("creeper").unwrap(), TrophyStyle::Statue);
        assert_eq!(trophy_style("phantom").unwrap(), TrophyStyle::Hanging);
        assert_eq!(trophy_style("bear").unwrap(), TrophyStyle::Wall);
        let statues = TROPHY_MOBS
            .iter()
            .filter(|m| trophy_style(m).unwrap() == TrophyStyle::Statue)
            .count();
        assert_eq!(statues, 6);
    }

    #[test]
    fn trophy_recipes_are_shaped_from_the_jar_patterns() {
        assert_eq!(trophy_pattern("bear").unwrap(), &["###", "#/#", "###"][..]);
        assert_eq!(
            trophy_pattern("creeper").unwrap(),
            &[" # ", "#/#", "# #"][..]
        );
        assert_eq!(trophy_pattern("phantom").unwrap(), &["@@@", "/#/"][..]);
        assert_eq!(TROPHY_COUNT, 1);
    }

    #[test]
    fn trophy_recipe_keys_are_the_jar_ingredients() {
        assert_eq!(
            trophy_recipe_keys("creeper").unwrap(),
            vec![("#", "minecraft:stone"), ("/", "minecraft:creeper_head")]
        );
        assert_eq!(
            trophy_recipe_keys("wolf").unwrap(),
            vec![("#", "#minecraft:planks"), ("/", "minecraft:bone")]
        );
        assert_eq!(
            trophy_recipe_keys("phantom").unwrap(),
            vec![
                ("@", "minecraft:iron_chain"),
                ("/", "#minecraft:planks"),
                ("#", "minecraft:phantom_membrane"),
            ]
        );
        assert!(trophy_recipe_keys("unobtanium").is_err());
    }

    #[test]
    fn trophy_tags_are_the_jar_names() {
        assert_eq!(TROPHIES_TAG, "handcrafted:trophies");
        assert_eq!(WALL_TROPHIES_TAG, "handcrafted:wall_trophies");
        assert_eq!(STATUE_TROPHIES_TAG, "handcrafted:statue_trophies");
        assert_eq!(HANGING_TROPHIES_TAG, "handcrafted:hanging_trophies");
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

    #[test]
    fn twenty_crockery_blocks_across_five_finishes_and_three_kinds() {
        assert_eq!(CROCKERY_COLOURS.len(), 5);
        assert_eq!(CROCKERY_KINDS.len(), 3);
        for colour in CROCKERY_COLOURS {
            for kind in CROCKERY_KINDS {
                assert_eq!(
                    crockery_id(colour, kind).unwrap(),
                    format!("handcrafted:{colour}_{kind}")
                );
            }
            assert_eq!(
                crockery_combo_id(colour).unwrap(),
                format!("handcrafted:{colour}_crockery_combo")
            );
        }
        assert!(crockery_id("unobtanium", "bowl").is_err());
        assert!(crockery_id("white", "spoon").is_err());
        assert!(crockery_combo_id("").is_err());
    }

    #[test]
    fn crockery_base_patterns_are_the_jar_patterns() {
        assert_eq!(CROCKERY_COUNT, 3);
        assert_eq!(crockery_base_pattern("bowl").unwrap(), &["# #", " # "][..]);
        assert_eq!(crockery_base_pattern("cup").unwrap(), &["#", "#"][..]);
        assert_eq!(crockery_base_pattern("plate").unwrap(), &["###"][..]);
        assert!(crockery_base_pattern("spoon").is_err());
    }

    #[test]
    fn crockery_finishes_resolve_their_base_material_or_dye() {
        assert_eq!(
            crockery_base_material("terracotta").unwrap(),
            Some("minecraft:terracotta")
        );
        assert_eq!(
            crockery_base_material("wood").unwrap(),
            Some("#minecraft:wooden_slabs")
        );
        assert_eq!(crockery_base_material("white").unwrap(), None);
        assert_eq!(crockery_dye("white").unwrap(), Some("minecraft:white_dye"));
        assert_eq!(crockery_dye("blue").unwrap(), Some("minecraft:blue_dye"));
        assert_eq!(
            crockery_dye("yellow").unwrap(),
            Some("minecraft:yellow_dye")
        );
        assert_eq!(crockery_dye("terracotta").unwrap(), None);
        assert_eq!(crockery_dye("wood").unwrap(), None);
        assert!(crockery_dye("unobtanium").is_err());
    }

    #[test]
    fn crockery_tags_are_the_jar_names() {
        assert_eq!(CROCKERY_TAG, "handcrafted:crockery");
        assert_eq!(CROCKERY_COMBOS_TAG, "handcrafted:crockery_combos");
    }

    #[test]
    fn combo_click_inserts_into_an_empty_slot_and_removes_by_empty_hand() {
        assert_eq!(combo_action(false, true), ComboAction::Insert);
        assert_eq!(combo_action(true, false), ComboAction::Remove);
        assert_eq!(combo_action(true, true), ComboAction::Nothing);
        assert_eq!(combo_action(false, false), ComboAction::Nothing);
    }

    #[test]
    fn pieces_stack_from_one_to_six_and_stop_at_the_cap() {
        assert_eq!(MAX_PIECES, 6);
        assert_eq!(pieces_next(1), Some(2));
        assert_eq!(pieces_next(2), Some(3));
        assert_eq!(pieces_next(5), Some(6));
        assert_eq!(pieces_next(6), None);
        assert_eq!(pieces_next(0), None);
        assert_eq!(pieces_next(7), None);
    }

    #[test]
    fn pieces_model_names_follow_upstream() {
        assert_eq!(pieces_name(1), Some("single"));
        assert_eq!(pieces_name(2), Some("double"));
        assert_eq!(pieces_name(3), Some("triple"));
        assert_eq!(pieces_name(4), Some("quadruple"));
        assert_eq!(pieces_name(5), Some("quintuple"));
        assert_eq!(pieces_name(6), Some("sextuple"));
        assert_eq!(pieces_name(0), None);
        assert_eq!(pieces_name(7), None);
    }

    #[test]
    fn storage_blocks_are_the_seven_storage_families_in_every_wood() {
        assert_eq!(STORAGE_FAMILIES.len(), 7);
        let ids = storage_block_ids();
        assert_eq!(ids.len(), 77);
        assert!(ids.contains(&"handcrafted:oak_cupboard".to_string()));
        assert!(ids.contains(&"handcrafted:warped_desk".to_string()));
        assert!(!ids.contains(&"handcrafted:oak_table".to_string()));
        let mut unique = ids.clone();
        unique.sort();
        unique.dedup();
        assert_eq!(unique.len(), ids.len());
        assert!(is_storage_block("handcrafted:spruce_shelf"));
        assert!(!is_storage_block("handcrafted:spruce_table"));
    }

    #[test]
    fn the_storage_container_is_the_27_slot_chest_menu() {
        assert_eq!(STORAGE_SLOTS, 27);
        assert_eq!(STORAGE_MENU, "minecraft:generic_9x3");
    }

    #[test]
    fn the_storage_screen_places_27_slots_on_the_chest_grid() {
        let slots = storage_slot_positions();
        assert_eq!(slots.len(), STORAGE_SLOTS);
        assert_eq!(slots[0], [8.0, 18.0]);
        assert_eq!(slots[8], [152.0, 18.0]);
        assert_eq!(slots[9], [8.0, 36.0]);
        assert_eq!(slots[26], [152.0, 54.0]);
    }

    #[test]
    fn a_hopper_reaches_every_storage_slot_from_every_face() {
        // Upstream's ContainerBlockEntity is a plain Container (a
        // RandomizableContainerBlockEntity), not a WorldlyContainer: a hopper
        // falls back to the whole container on every face, both putting in
        // and taking out.
        let (faces, inputs, outputs) = storage_hopper_access();
        let all: Vec<usize> = (0..STORAGE_SLOTS).collect();
        assert_eq!(all.len(), 27);
        assert_eq!(faces.len(), 6);
        for (direction, face) in faces.iter().enumerate() {
            assert_eq!(face, &all, "face {direction} does not reach every slot");
        }
        assert_eq!(inputs, all);
        assert_eq!(outputs, all);
    }

    #[test]
    fn the_open_state_follows_the_viewer_count() {
        // 0 -> n opens, n -> 0 closes.
        assert_eq!(open_next(0, 1), Some(true));
        assert_eq!(open_next(0, 5), Some(true));
        assert_eq!(open_next(1, 0), Some(false));
        assert_eq!(open_next(5, 0), Some(false));
        // A second viewer keeps it open: a change among open viewers is no
        // change, so the host's close with a guest still viewing writes nothing.
        assert_eq!(open_next(1, 2), None);
        assert_eq!(open_next(2, 1), None);
        assert_eq!(open_next(0, 0), None);
    }

    #[test]
    fn the_comparator_signal_is_the_vanilla_container_signal() {
        // An empty container has no signal.
        assert_eq!(container_signal(&[], STORAGE_SLOTS), 0);
        assert_eq!(container_signal(&[None, None], STORAGE_SLOTS), 0);
        // One full stack of 27: floor(1/27*14) + 1 = 1.
        assert_eq!(container_signal(&[Some((64, 64))], STORAGE_SLOTS), 1);
        // Even part of a stack crosses zero: floor(0.5/27*14) + 1 = 1.
        assert_eq!(container_signal(&[Some((32, 64))], STORAGE_SLOTS), 1);
        // Two full stacks: floor(2/27*14) + 1 = 2.
        assert_eq!(
            container_signal(&[Some((64, 64)), Some((64, 64))], STORAGE_SLOTS),
            2
        );
        // Fourteen full stacks: floor(14/27*14) + 1 = 8.
        let fourteen = vec![Some((64, 64)); 14];
        assert_eq!(container_signal(&fourteen, STORAGE_SLOTS), 8);
        // Every slot full is the maximum, 15.
        let full = vec![Some((64, 64)); STORAGE_SLOTS];
        assert_eq!(container_signal(&full, STORAGE_SLOTS), 15);
        // A mod can write a stack over its limit; the average clamps at 1,
        // so a double-full container still reads 15, not 29.
        let over = vec![Some((64, 64)); STORAGE_SLOTS * 2];
        assert_eq!(container_signal(&over, STORAGE_SLOTS), 15);
        // A zero max stack counts as 1 rather than dividing by zero.
        assert_eq!(container_signal(&[Some((2, 0))], STORAGE_SLOTS), 2);
        // A zero-size container cannot divide by zero either.
        assert_eq!(container_signal(&[], 0), 0);
    }

    #[test]
    fn the_combo_comparator_signal_reads_its_one_slot() {
        assert_eq!(COMBO_SLOTS, 1);
        // An empty display slot has no signal.
        assert_eq!(combo_signal(None), 0);
        // One bowl of a 64 stack: floor(1/64 * 14) + 1 = 1.
        assert_eq!(combo_signal(Some((1, 64))), 1);
        // Half a stack fills half the only slot: floor(0.5 * 14) + 1 = 8.
        assert_eq!(combo_signal(Some((32, 64))), 8);
        // A full stack fills the only slot: the maximum, 15.
        assert_eq!(combo_signal(Some((64, 64))), 15);
        // An unstackable item is a full slot at one: 15.
        assert_eq!(combo_signal(Some((1, 1))), 15);
    }
}
