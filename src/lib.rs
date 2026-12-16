//! Handcrafted — slice 1: table family (11 woods). Pure rules in [`runtime`].
pub mod runtime;

use mod_api::{self, Hooks};

#[derive(Default)]
struct Mod;

#[mod_api::horizon_mod]
impl Hooks for Mod {}
