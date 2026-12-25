//! Handcrafted - furniture families of the ATM10 pack. Pure rules in
//! [`runtime`], game glue in [`support`].
pub mod runtime;
pub mod support;

use mod_api::{
    self, Flow, Hooks, HostSide, ModContainerViewersEvent, Registrar, RegistrationContext,
    RightClickBlockEvent, ServerHost,
};

#[derive(Default)]
struct Mod;

#[mod_api::horizon_mod]
impl Hooks for Mod {
    /// Declare the crockery combo's block-entity type, its Part and its
    /// one-slot internal container (slice 17), and the 27-slot container
    /// the seven storage-shaped families share (slice 19).
    fn register(&self, r: &mut dyn Registrar, _cx: &RegistrationContext) {
        support::declare(r);
    }

    /// A click on a combo stores the held item or returns the stored one
    /// (`CrockeryComboBlock.useItemOn` / `useWithoutItem`); a click with a
    /// crockery piece on its own stack grows it up to six
    /// (`CrockeryBlock.canBeReplaced` / `getStateForPlacement`).
    fn right_click_block(&self, host: HostSide<'_>, event: &mut RightClickBlockEvent<'_>) -> Flow {
        support::right_click_block(host, event)
    }

    /// The shared storage container's viewer count changed: the block shows
    /// itself open while anyone has it open, as vanilla's
    /// `ContainerOpenersCounter` drives a barrel's `open` property.
    fn mod_container_viewers(
        &self,
        host: &mut dyn ServerHost,
        event: &mut ModContainerViewersEvent<'_>,
    ) {
        support::mod_container_viewers(host, event);
    }
}
