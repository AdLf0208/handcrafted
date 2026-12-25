//! Game-side glue for the crockery combos and pieces (slices 17-18) and the
//! storage-shaped families' container (slice 19), its `open` state (slice 21),
//! its comparator output (slice 22) and the combos' comparator output (slice
//! 23).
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

use std::collections::HashMap;
use std::sync::{LazyLock, Mutex};

use mod_api::{
    AnalogOutputEvent, BlockClick, BlockEntityPart, BlockEntityTickEvent, BlockEntityTickReply,
    BlockEntityTicksEvent, BlockPart, Flow, Hand, HasAnalogOutputEvent, Host, HostSide,
    HostTransaction, InteractionResult, LevelHost, LevelRandomHost, LevelRef, ModContainer,
    ModContainerViewersEvent, NeighbourUpdate, PreRemoveSideEffectsEvent, Registrar,
    RightClickBlockEvent, Screen, ScreenEvent, ServerHost, SoundSource,
};

use crate::runtime::{
    CROCKERY_COLOURS, CROCKERY_KINDS, ComboAction, STORAGE_MENU, STORAGE_SLOTS, combo_action,
    container_signal, crockery_combo_id, crockery_id, is_storage_block, open_next, pieces_next,
    storage_block_ids, storage_hopper_access, storage_slot_positions,
};

/// The comparator signals the storage blocks published, keyed by level id and
/// position.
type AnalogCache = HashMap<(String, [i32; 3]), i32>;

/// The comparator signal each storage block last published. `analog_output`
/// is handed no block-entity handle to read the container from, so the
/// block-entity tick computes the signal and leaves it here for the comparator
/// to read (the `actuallyadditions` pattern).
static ANALOG: LazyLock<Mutex<AnalogCache>> = LazyLock::new(|| Mutex::new(HashMap::new()));

/// The signal last published at `pos` in `dimension`, if the block ticked yet.
fn analog_at(dimension: &str, pos: [i32; 3]) -> Option<i32> {
    ANALOG
        .lock()
        .unwrap_or_else(std::sync::PoisonError::into_inner)
        .get(&(dimension.to_owned(), pos))
        .copied()
}

/// Publish a storage block's comparator signal and wake the comparators
/// beside it when it changes: `Level.updateNeighbourForOutputSignal`, which
/// upstream's `ContainerBlockEntity.setChanged` runs on every contents change.
fn publish_analog(host: &mut dyn ServerHost, pos: [i32; 3], signal: i32) {
    let dimension = host.dimension().to_owned();
    let changed = {
        let mut map = ANALOG
            .lock()
            .unwrap_or_else(std::sync::PoisonError::into_inner);
        map.insert((dimension, pos), signal) != Some(signal)
    };
    if !changed {
        return;
    }
    let Some(level) = host.level(host.dimension()) else {
        return;
    };
    if let Some(state) = level.block_state(&*host, pos) {
        let _ = level.update_neighbors(host, pos, state, NeighbourUpdate::OutputSignal);
    }
}

/// The block-entity type id, in this mod's namespace.
const COMBO_TYPE: &str = "crockery_combo";

/// The block-entity type id the storage-shaped families share, in this mod's
/// namespace (upstream `ModBlockEntityTypes.CONTAINER`).
const STORAGE_TYPE: &str = "container";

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

/// The shared storage container: 27 slots, every one of them reached from
/// every face for both putting in and taking out, as a plain vanilla
/// `Container` answers a hopper (upstream's `ContainerBlockEntity` is not a
/// `WorldlyContainer`), shown through the 9x3 chest menu.
fn storage_container() -> ModContainer {
    let (faces, inputs, outputs) = storage_hopper_access();
    ModContainer {
        slots: STORAGE_SLOTS,
        faces,
        inputs,
        outputs,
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
impl BlockPart for StoragePart {
    /// `CupboardBlock.hasAnalogOutputSignal` (and the six siblings): a storage
    /// block is read by comparators.
    fn has_analog_output(&self, level: &dyn LevelHost, event: &mut HasAnalogOutputEvent) {
        if level.state_block(event.state).is_some_and(is_storage_block) {
            event.output = true;
        }
    }

    /// `CupboardBlock.getAnalogOutputSignal`
    /// (`AbstractContainerMenu.getRedstoneSignalFromContainer`): the signal the
    /// block-entity tick published for this container.
    fn analog_output(&self, level: &dyn LevelHost, event: &mut AnalogOutputEvent) {
        if !level.state_block(event.state).is_some_and(is_storage_block) {
            return;
        }
        if let Some(signal) = analog_at(
            event.dimension.key().id(),
            [event.pos.x, event.pos.y, event.pos.z],
        ) {
            event.output = signal;
        }
    }
}

#[mod_api::horizon_part]
impl BlockEntityPart for StoragePart {
    /// `EntityBlock.getTicker`: the storage container ticks to materialise its
    /// slots.
    fn block_entity_ticks(&self, _host: &dyn Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick: give a fresh container its 27 slots (saving only when
    /// the size really changed), then publish the container's comparator signal
    /// so a changed contents wakes the comparators beside it.
    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        if event.entity.items.len() != STORAGE_SLOTS {
            event.entity.items.resize(STORAGE_SLOTS, None);
            *event.reply = BlockEntityTickReply::Changed;
        }
        let slots: Vec<Option<(u32, u32)>> = event
            .entity
            .items
            .iter()
            .map(|slot| {
                slot.as_ref().map(|stack| {
                    (
                        stack.count(),
                        host.max_stack_size(stack.item()).unwrap_or(64).max(1),
                    )
                })
            })
            .collect();
        publish_analog(host, event.pos, container_signal(&slots, STORAGE_SLOTS));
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
        slots: crate::runtime::COMBO_SLOTS,
        faces: std::array::from_fn(|_| Vec::new()),
        inputs: Vec::new(),
        outputs: Vec::new(),
        menu: None,
    }
}

/// The combo's block-entity half.
pub struct ComboPart;

#[mod_api::horizon_part]
impl BlockPart for ComboPart {
    /// `CrockeryComboBlock` is a block with a block entity, so a comparator
    /// reads it: the port models its single stack as a one-slot container.
    fn has_analog_output(&self, level: &dyn LevelHost, event: &mut HasAnalogOutputEvent) {
        if level.state_block(event.state).is_some_and(is_combo) {
            event.output = true;
        }
    }

    /// The signal the combo's block-entity tick published for its one slot.
    fn analog_output(&self, level: &dyn LevelHost, event: &mut AnalogOutputEvent) {
        if !level.state_block(event.state).is_some_and(is_combo) {
            return;
        }
        if let Some(signal) = analog_at(
            event.dimension.key().id(),
            [event.pos.x, event.pos.y, event.pos.z],
        ) {
            event.output = signal;
        }
    }
}

#[mod_api::horizon_part]
impl BlockEntityPart for ComboPart {
    /// The combo ticks to materialise its one slot and publish its signal.
    fn block_entity_ticks(&self, _host: &dyn Host, event: &mut BlockEntityTicksEvent<'_>) {
        event.ticks = true;
    }

    /// One server tick: size the display slot once, then publish its
    /// comparator signal so a stored or taken item wakes the comparators
    /// beside the combo.
    fn block_entity_tick(&self, host: &mut dyn ServerHost, event: &mut BlockEntityTickEvent<'_>) {
        if event.entity.items.len() != crate::runtime::COMBO_SLOTS {
            event.entity.items.resize(crate::runtime::COMBO_SLOTS, None);
            *event.reply = BlockEntityTickReply::Changed;
        }
        let slot = event
            .entity
            .items
            .first()
            .and_then(|slot| slot.as_ref())
            .map(|stack| {
                (
                    stack.count(),
                    host.max_stack_size(stack.item()).unwrap_or(64).max(1),
                )
            });
        publish_analog(host, event.pos, crate::runtime::combo_signal(slot));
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
