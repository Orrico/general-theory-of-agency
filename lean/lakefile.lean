import Lake
open Lake DSL

package «gta_core» where
  version := v!"0.7.0"

@[default_target]
lean_lib «GTA» where
  roots := #[`GTA.Core]
