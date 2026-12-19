//! Game-side glue for the crockery combos and pieces (slices 17-18) and the
//! storage-shaped families' container (slice 19) and its `open` state (slice
//! 21).
//!
//! [`crate::runtime`] holds the rules: which pieces and combos exist, how the
//! base recipes are shaped, what a click on a combo does, how far a piece
//! stack grows, and which storage blocks share the 27-slot container. This
//! module is the only place that reads the game and writes it back: the one
//! `crockery_combo` block-entity type its five blocks share, the Part that
//! owns its one display slot, the click that stores or returns the held item,
//! the contents a broken combo drops beside itself, the click that stacks
//! a crockery piece up to six, and the one `container` block-entity type the
//! seven storage-shaped families share as the vanilla 9x3 chest menu.
//!
//! Upstream's `CrockeryComboBlockEntity` is a plain one-stack block entity
//! (no menu, no item handler); `CrockeryComboBlock` inserts one copy of a held
//! stack into an empty slot, takes the stored stack out on an empty-hand
//! click, and drops it in `onRemove`. `CrockeryBlock` stacks `pieces` 1..6 by
//! placement merge (`canBeReplaced` + `getStateForPlacement`). Upstream's
//! `ContainerBlockEntity` (one type, `ModBlockEntityTypes.CONTAINER`) holds 27
//! slots for the cupboard, desk, side table, nightstand, shelf, drawer and
//! counter blocks and opens `ChestMenu.threeRows`. Upstream keeps no opener
//! count (its `startOpen`/`stopOpen` only play sounds), but the barrel template
//! this port declares carries the `open` property, so the block shows itself
//! open while a menu has it, driven from `mod_container_viewers`.

use mod_api::{
    BlockClick, BlockEntityPart, BlockEntityTickEvent, BlockEntityTickReply, BlockEntityTicksEvent,
    BlockPart, Flow, Hand, Host, HostSide, HostTransaction, InteractionResult, LevelRandomHost,
    LevelRef, ModContainer, ModContainerViewersEvent, PreRemoveSideEffectsEvent, Registrar,
    RightClickBlockEvent, Screen, ScreenEvent, ServerHost, SoundSource,
};

use crate::runtime::{
    CROCKERY_COLOURS, CROCKERY_KINDS, ComboAction, STORAGE_MENU, STORAGE_SLOTS, combo_action,
    crockery_combo_id, crockery_id, is_storage_block, open_next, pieces_next, storage_block_ids,
    storage_slot_positions,
};

/// The block-entity type id, in this mod's namespace.
const COMBO_TYPE: &str = "crockery_combo";

/// The block-entity type id the storage-shaped families share, in this mod's
/// namespace (upstream `ModBlockEntityTypes.CONTAINER`).
const STORAGE_TYPE: &str = "container";

/// The one display slot of a combo.
const COMBO_SLOTS: usize = 1;

/// The sound a stored item makes (`SoundEvents.ITEM_FRAME_ADD_ITEM`).
const ADD_ITEM_SOUND: &str = "minecraft:block.itemframe.add_item";

/// The sound a returned item makes (`SoundEvents.ITEM_FRAME_REMOVE_ITEM`).
const REMOVE_ITEM_SOUND: &str = "minecraft:block.itemframe.remove_item";

/// The five combo blocks, in `runtime`'s finish order.
fn combo_blocks() -> Vec<String> {
    CROCKERY_COLOURS
        .iter()
        .filter_map(|colour| crockery_combo_id(colour).ok())
        .collect()
}

/// Declare the block-entity type the five combos share, the Part that answers
/// its moments, and the one-slot internal container of each combo block: no
/// face reaches it (upstream has no item handler) and no menu opens it.
pub fn declare(r: &mut dyn Registrar) {
    let blocks = combo_blocks();
    let refs: Vec<&str> = blocks.iter().map(String::as_str).collect();
    let kind = r.block_entity_type(COMBO_TYPE).blocks(&refs).build();
    r.block_entity_part(&kind, ComboPart)
        .expect("the combo Part attaches to the type this mod declares");
    for block in &blocks {
        let key = r.block_key(block);
        r.block_container(&key, combo_container());
        // The Part's `pre_remove_side_effects` drops the stored stack itself
        // (upstream's `onRemove`), so the engine's generic container spill must
        // not drop a second copy.
        r.block_container_keeps_contents(&key);
    }
    declare_storage(r);
}

/// Declare upstream's shared `ContainerBlockEntity` over the seven
/// storage-shaped families: one block-entity type, its Part, and the 27-slot
/// container each block shows as the vanilla 9x3 chest menu.
fn declare_storage(r: &mut dyn Registrar) {
    let blocks = storage_block_ids();
    let refs: Vec<&str> = blocks.iter().map(String::as_str).collect();
    let kind = r.block_entity_type(STORAGE_TYPE).blocks(&refs).build();
    r.block_entity_part(&kind, StoragePart)
        .expect("the storage Part attaches to the type this mod declares");
    for block in &blocks {
        let key = r.block_key(block);
        r.block_container(&key, storage_container());
    }
}

/// The shared storage container: 27 slots, no face reaching it (upstream's
/// `ContainerBlockEntity` is a plain `Container`, not a `WorldlyContainer`),
/// no input or output, shown through the 9x3 chest menu.
fn storage_container() -> ModContainer {
    ModContainer {
        slots: STORAGE_SLOTS,
        faces: std::array::from_fn(|_| Vec::new()),
        inputs: Vec::new(),
        outputs: Vec::new(),
        menu: Some(STORAGE_MENU.to_owned()),
    }
}

/// The storage blocks' block-entity half: upstream's `ContainerBlockEntity`
/// holds the 27 slots the container declaration gives it, and lays them out on
/// the vanilla 9x3 chest screen. The game materialises the slots on the first
/// tick (a freshly placed block entity starts with an empty item list, which a
/// menu would show as zero slots).
pub struct StoragePart;

#[mod_api::horizon_part]
impl BlockPart for StoragePart {}

#[mod_api::horizon_part]
impl BlockEntityPart for StoragePart {
    /// `EntityBlock.getTicker`: the storage container ticks to materialise its
    /// slots.
    fn block_entity_ticks(&self, _host: &dyn Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick: give a fresh container its 27 slots, and save only
    /// when the size really changed.
    fn block_entity_tick(&self, _host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        if event.entity.items.len() == STORAGE_SLOTS {
            return;
        }
        event.entity.items.resize(STORAGE_SLOTS, None);
        *event.reply = BlockEntityTickReply::Changed;
    }

    /// The container's screen: the vanilla chest panel, each of the 27 slots
    /// on its 9x3 grid and the player inventory beneath it
    /// (`ChestMenu.threeRows`).
    fn screen(&self, _host: &dyn Host, event: &mut ScreenEvent<'_>) -> Option<Screen> {
        if !is_storage_block(event.block) {
            return None;
        }
        Some(Screen {
            width: 176.0,
            height: 166.0,
            slots: storage_slot_positions().into_iter().map(Some).collect(),
            inventory_y: 84.0,
            inventory_x: 8.0,
            ..Screen::default()
        })
    }
}

/// The shared storage container's viewer count changed: the block shows
/// itself open while anyone has it open, as vanilla's `ContainerOpenersCounter`
/// drives a barrel's `open` property (0 -> n opens, n -> 0 closes, a change
/// among open viewers leaves it open). The event names the level, so the block
/// is read there and only this port's storage blocks are written.
pub fn mod_container_viewers(host: &mut dyn ServerHost, event: &ModContainerViewersEvent<'_>) {
    if event.dimension != host.dimension() {
        return;
    }
    let Some(open) = open_next(event.previous, event.viewers) else {
        return;
    };
    let Some(level) = host.level(event.dimension) else {
        return;
    };
    let Some(block) = level.block(&*host, event.pos) else {
        return;
    };
    if !is_storage_block(&block.id(&*host)) {
        return;
    }
    let _ = host.set_block_property(event.pos, "open", if open { "true" } else { "false" });
}

/// The combo's container: one slot, reached by no face, no input and no
/// output (upstream has no automation access), and no menu.
fn combo_container() -> ModContainer {
    ModContainer {
        slots: COMBO_SLOTS,
        faces: std::array::from_fn(|_| Vec::new()),
        inputs: Vec::new(),
        outputs: Vec::new(),
        menu: None,
    }
}

/// The combo's block-entity half.
pub struct ComboPart;

#[mod_api::horizon_part]
impl BlockPart for ComboPart {}

#[mod_api::horizon_part]
impl BlockEntityPart for ComboPart {
    /// The combo ticks only to materialise its one slot.
    fn block_entity_ticks(&self, _host: &dyn Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick: size the display slot once.
    fn block_entity_tick(&self, _host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        if event.entity.items.len() != COMBO_SLOTS {
            event.entity.items.resize(COMBO_SLOTS, None);
            *event.reply = BlockEntityTickReply::Changed;
        }
    }

    /// `CrockeryComboBlock.onRemove`: the stored item leaves with the block,
    /// as a drop of its own (the combo's loot table drops the block).
    fn pre_remove_side_effects(
        &self,
        _level: &mut dyn LevelRandomHost,
        event: &mut PreRemoveSideEffectsEvent<'_>,
    ) {
        if let Some(Some(stack)) = event.entity.items.first() {
            event.drops.push(stack.clone());
        }
    }
}

/// Whether `id` is one of the combo blocks.
fn is_combo(id: &str) -> bool {
    combo_blocks().iter().any(|block| block == id)
}

/// Whether `id` is one of the 15 crockery piece blocks.
fn is_piece(id: &str) -> bool {
    CROCKERY_COLOURS.iter().any(|colour| {
        CROCKERY_KINDS
            .iter()
            .any(|kind| crockery_id(colour, kind).is_ok_and(|piece| piece == id))
    })
}

/// A click with a crockery piece on a stack of the same piece: upstream
/// `CrockeryBlock.canBeReplaced` plus `getStateForPlacement` merge the held
/// item into the clicked block, one per click up to six pieces.
fn stack_piece(
    server: &mut dyn ServerHost,
    level: LevelRef,
    click: &BlockClick<'_>,
    event: &mut RightClickBlockEvent<'_>,
    block_id: &str,
) -> Flow {
    let Some(held) = click.stack.filter(|stack| stack.count() > 0) else {
        return Flow::Continue;
    };
    let Some(player) = server.player(click.player) else {
        return Flow::Continue;
    };
    // `canBeReplaced` refuses while the player uses the block secondarily
    // (sneaking): the game then places beside it instead of merging.
    if player.is_secondary_use_active(&*server).unwrap_or(false) {
        return Flow::Continue;
    }
    // Only the clicked piece itself merges (`getItemInHand().is(this.asItem())`).
    if held.item().id(&*server) != block_id {
        return Flow::Continue;
    }
    let Some(pieces) = level
        .block_property(&*server, click.pos, "pieces")
        .and_then(|value| value.parse::<u32>().ok())
    else {
        return Flow::Continue;
    };
    let Some(next) = pieces_next(pieces) else {
        return Flow::Continue;
    };
    if !server.set_block_property(click.pos, "pieces", &next.to_string()) {
        return Flow::Continue;
    }
    let hand_slot = match click.hand {
        Hand::Main => player.selected_slot(&*server).map(|slot| slot as u32),
        Hand::Off => Some(40),
    };
    if let Some(hand_slot) = hand_slot
        && !player.is_creative(&*server).unwrap_or(false)
    {
        let _ = player.set_inventory_slot(server, hand_slot, held.clone().shrink(1));
    }
    *event.cancellation_result = InteractionResult::Success;
    Flow::Cancel
}

/// A click on a storage block opens its shared 27-slot menu, as upstream's
/// `CupboardBlock.useItemOn` (and the six siblings) call
/// `player.openMenu(container)`. A sneaking click is left to the game, which
/// places the held item instead, as vanilla's barrel does.
fn open_storage_menu(
    server: &mut dyn ServerHost,
    level: LevelRef,
    click: &BlockClick<'_>,
    event: &mut RightClickBlockEvent<'_>,
) -> Flow {
    let Some(player) = server.player(click.player) else {
        return Flow::Continue;
    };
    if player.is_secondary_use_active(&*server).unwrap_or(false) {
        return Flow::Continue;
    }
    let Some(entity) = server.block_entity(level, click.pos) else {
        return Flow::Continue;
    };
    match player.open_menu(server, entity) {
        Ok(true) => {
            *event.cancellation_result = InteractionResult::Success;
            Flow::Cancel
        }
        _ => Flow::Continue,
    }
}

/// A click on a combo: store one copy of the held stack in an empty slot, or
/// return the stored stack to the world with an empty hand (upstream
/// `CrockeryComboBlock.useItemOn` then `useWithoutItem`).
pub fn right_click_block(host: HostSide<'_>, event: &mut RightClickBlockEvent<'_>) -> Flow {
    if event.cancelled {
        return Flow::Continue;
    }
    let click = event.click;
    let HostSide::Server(server) = host else {
        return Flow::Continue;
    };
    let Some(level) = server.level(server.dimension()) else {
        return Flow::Continue;
    };
    let Some(block) = level.block(&*server, click.pos) else {
        return Flow::Continue;
    };
    let id = block.id(&*server);
    if is_piece(&id) {
        return stack_piece(server, level, click, event, &id);
    }
    if is_storage_block(&id) {
        return open_storage_menu(server, level, click, event);
    }
    if !is_combo(&id) {
        return Flow::Continue;
    }
    let held = click.stack.filter(|stack| stack.count() > 0);
    let Some(entity) = server.block_entity(level, click.pos) else {
        return Flow::Continue;
    };
    let stored = entity.item_slot(&*server, 0).ok().flatten();
    match combo_action(stored.is_some(), held.is_some()) {
        ComboAction::Insert => {
            let Some(held) = held else {
                return Flow::Continue;
            };
            let Some(player) = server.player(click.player) else {
                return Flow::Continue;
            };
            let hand_slot = match click.hand {
                Hand::Main => player.selected_slot(&*server).map(|slot| slot as u32),
                Hand::Off => Some(40),
            };
            let Some(hand_slot) = hand_slot else {
                return Flow::Continue;
            };
            let mut one = held.clone();
            if one.set_count(1).is_err() {
                return Flow::Continue;
            }
            let remainder = held.clone().shrink(1);
            let creative = player.is_creative(&*server).unwrap_or(false);
            let written = server.transaction(|host, tx| -> Result<(), ()> {
                entity
                    .set_item_slot(host, tx, 0, Some(one.clone()))
                    .map_err(|_| ())?;
                if !creative {
                    player
                        .set_inventory_slot(host, hand_slot, remainder.clone())
                        .map_err(|_| ())?;
                }
                Ok(())
            });
            if written.is_err() {
                return Flow::Continue;
            }
            let _ = entity.set_changed(server);
            let _ = level.play_sound(
                server,
                ADD_ITEM_SOUND,
                centre(click.pos),
                SoundSource::Blocks,
                1.0,
                1.0,
            );
            *event.cancellation_result = InteractionResult::Success;
            Flow::Cancel
        }
        ComboAction::Remove => {
            let Some(stored) = stored else {
                return Flow::Continue;
            };
            let cleared = server.transaction(|host, tx| -> Result<(), ()> {
                entity
                    .set_item_slot(host, tx, 0, None)
                    .map(|_| ())
                    .map_err(|_| ())
            });
            if cleared.is_err() {
                return Flow::Continue;
            }
            let _ = entity.set_changed(server);
            let _ = level.spawn_item(
                server,
                f64::from(click.pos[0]) + 0.5,
                f64::from(click.pos[1]) + 0.5,
                f64::from(click.pos[2]) + 0.5,
                stored,
                10,
            );
            let _ = level.play_sound(
                server,
                REMOVE_ITEM_SOUND,
                centre(click.pos),
                SoundSource::Blocks,
                1.0,
                1.0,
            );
            *event.cancellation_result = InteractionResult::Success;
            Flow::Cancel
        }
        ComboAction::Nothing => Flow::Continue,
    }
}

/// The centre of block `pos`, where a combo's sounds play.
fn centre(pos: [i32; 3]) -> [f64; 3] {
    [
        f64::from(pos[0]) + 0.5,
        f64::from(pos[1]) + 0.5,
        f64::from(pos[2]) + 0.5,
    ]
}
