# Things of the planets

Everything that stands on a planet is made here in Blender out of bevelled blocks, spikes and
crystals, in the style of the creatures, and written as text into `src/shared/WorldPlates`. The game
builds the meshes from it (`src/client/Scenery/Models.luau`); nothing is uploaded to Roblox.

- `kit.py`: the tools. `<world>.py`: the things of one planet. `magma.py` is the pattern for all.
- `sh build.sh <world> check` counts triangles; `sheet <out.png> [names]` draws a picture of them;
  `emit` writes them into the game.

How a thing gets into the game:

- `Kit.look(parent, name, frame, scale)` on the server returns a Model for the simple parts. Players
  bump into those parts; clients hide them and show the thing `name` with its foot at `frame`. Lights,
  fire and smoke in the parts stay visible. A part with the attribute `Keep` stays visible too.
- These names are used by themselves when they exist: `<world>_cliff1..3` (walls), `_patch1..2`
  (plates on the ground, white), `_ledge`, `_basket`, `_post`, `_lantern`.
- Small things without collision are scattered by `props` in `src/client/Scenery/Themes.luau`; `kind`
  is the name of the thing.

Limits: 26000 triangles for a planet, 5000 for one thing. Names begin with the world.
- `wild.py` (plants, used by jungle and dino) and `flicker.py` (`settle()` lifts surfaces that share a
  plane, used by horror and shadow) are helpers for every world.
- A wrapper with the attributes `Hub` (CFrame) and `Turn` (radians per second) turns around the Z axis
  of its hub; with `Upright` it only rides along, like the gondolas of the ferris wheel.
