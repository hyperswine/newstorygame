# New Story

A 2.5D side-view RPG for FP-RISC on QOS. Start at Bellroot Station and talk to Iona
about the stranded tram. Find its relay in the Overgrown Railworks, disable the
maintenance machine at the Lantern Pump, open the return valve in the east gallery,
and fit the relay to reopen the line. It is a port of the single-file three.js
prototype `25d-platformer-prototype.html`, kept in the same shape: one model, one
`update` per input, one `view` per frame.

![The slash effect over the level, captured from the running game](evidence/slash.png)

## Install and run

Needs a QOS Portable SDK whose `std/game` has the `KeysUp` subscription (key releases,
[docs/2026-11-23-KEY-RELEASE.md](https://github.com/hyperswine/fprisc/blob/main/docs/2026-11-23-KEY-RELEASE.md)),
and `qos.toml` requires 0.6.5 or later in the 0.6 series. Tested on macOS ARM64.
If the signed index has yet to offer 0.6.5, use a local 0.6.5 SDK archive
with `qosmeta install --archive PATH`.

```sh
brew install hyperswine/tap/fprisc hyperswine/tap/qos-portable   # fprisc provides sol
git clone https://github.com/hyperswine/newstorygame.git
cd newstorygame
qos build
qos run
```

## Visual assets

The courier's coat and cap, Iona's helmet, Track Ram armor and horns,
branching trunks, cloud banks, leaves, slash trails and spark shards are authored in `models/art/*.coscad`.
`models/art/art.fpr` is the generated mesh registry. Like Terra II, New Story
embeds it as named triangle meshes and supplies transforms and colors in its
scene. Builds use the generated module directly.

Outdoor scenes use translucent cloud banks with three silhouettes and a
gradually changing sun. Deep ground slabs show soil, shale, bedrock, water
pockets and buried pipe ends below the playable surface.

To regenerate after editing a model, run `sol scripts/bake-art.sol` from the repository root, with CoScad
1.6 or later and Sol. The script uses `../qos/tools/mkmesh.sol`; set
`QOS_SRC` if the QOS checkout lives elsewhere and `COSCAD` if using a
checkout-built CoScad binary.

## Controls

Use Left and Right to walk, Up and Down to climb, and **Space** to jump. Hold **Down** and press **Space** to drop through a raised platform.
Press **Up** at a map exit to travel, or **F** to interact with people, objects,
and the tram. **Esc** closes the tram board or saves and quits. **P** captures a frame. Walk into loot to take it.

**Q** slashes, **W** fires Burst at level 3, and **E** dashes at level 4.
**R** casts upward Lightning at level 5. **M** toggles music. Jump accepts a quick tap just before
landing or just after leaving a ledge.

Level 2 unlocks a three-hit Slash combo. At level 2, press **F** at the blade bench just west of the Bellroot tram to **Temper Slash**. The upgrade widens the hit area and adds a gold trail and sparks. Tap **Q** again as a hit lands, or hold
it to keep swinging. The HUD tracks the combo and highlights the finisher.
Moss Hoppers crouch before they leap.
Rivet Beetles brace with their orange shield raised. Strike from behind or wait
for their recovery. A landed slash briefly freezes the courier and the foe, and a
damage number rises off the hit. The Slash finisher and Burst also nudge the camera.
Fallen field foes return to their posts after a short delay, never next to you.
Bellroot Station stays quiet, and the Lantern Pump machine does not come back.
Learn Burst before entering the pump by fighting along the
Railworks main path or inspecting the viaduct signal box. Take the lamp-marked
brass ladder past the midpoint, then jump the break in the upper deck. You can
also climb directly to the box from below. Fire across the pump gap when the
core turns orange, and jump over any ground pulse it fires. When the machine
is down, cross the gap and follow the east gallery to the return valve. Take
the catwalk jump or the ladder below the valve, then return to the pump
controls to fit the relay.
Iona trades a wider Burst glove for two copper teeth. Milestones save to the QOS
disk and a reopened adventure starts back at Bellroot.

### Briarwood Wilds

Take the west gate out of Bellroot Station for an optional wilderness route
with fourteen respawning mobs and eight raised platforms. Follow the ground
trail or climb and jump between the canopy shelves. Thorncaps stay rooted
and glow before lobbing an arcing seed. Jump over the seed or drop from a
shelf, then close in while the Thorncap recovers.

### Glasswind Terrace

After restoring the tram, press **F** at any stop to open the destination board.
Use **Up** or **Down** to select Bellroot Station, the Lantern Pump, or Glasswind
Terrace, and **F** to board. Read the maintenance drill beside the
stop to reach level 4. **E** dashes on the ground with a short recovery between
uses. Wait for the Track Ram to start moving, dash through it, then turn and
strike during its recovery.

Talk to Mirel by the market. Cross Windworks and press **F** on the brass
service deck to ride it up to the garden. Clear the garden Track Ram and use
the relay to restore normal freight service. The lift then runs faster in both
directions, and its return to service opens the produce stall in the market.
The maintenance ladder at the far end also connects the ground and garden.

Along Windworks, the brass ladder beside the greenhouse leads to an optional
roof jump. Use Burst when the Glasswing lights up before its dive. The cache
holds a brass governor. Bring it to Iona for boots that shorten Dash recovery
from 720 ms to 470 ms.

### Siltglass Cistern

After learning Dash, look for the hatch on the lower walk beside the
Glasswind greenhouse. Jump the shallow service trench, recover the coil,
and climb to the east sluice. The coil unlocks level 5 if you have yet to
reach it. Stand below the overhead relay and press **R**. Press **F** to
open the sluice, then use its service shaft to travel directly between the
east deck and Glasswind. The west entrance remains usable throughout.
Opening the sluice is saved with your adventure.

Ordinary mobs return to their original positions at full health after 14–24
seconds of game time. A nearby player delays the spawn. Timers carry across
map visits during the session. The pump boss and the garden's quest-blocking
Ram stay defeated.

Mobile mobs patrol near their spawn and pursue players along the platforms.
They can hop to reachable ledges and drop between floors. Aggro fades
faster at a distance, then they return to their patrol. Thorncaps and the
Lantern Pump machine are rooted, and the garden Ram guards its own deck.

The original soundtrack is authored in
[`models/music/siltglass.neomusic`](models/music/siltglass.neomusic).
To regenerate the MP3 with NeoMusic, run:

```sh
neo-music render models/music/siltglass.neomusic -o models/music/siltglass.mp3 --loop --mp3-quality 5
```

## Fresh playthrough

From the game checkout after `qos build`, launch with a separate adventure disk.

```sh
playtest_dir=$(mktemp -d)
qos run . --disk "$playtest_dir/newstory.disk"
```

Time the trip from Iona's first conversation to riding the restored tram back.
Note where you paused to explore, missed a cue, or retried a fight or jump.

## Test

The window harness needs a Sol toolchain with `sol/lib/fifo`.

```sh
sol project.sol test
```

Two legs. The headless leg (`tests/game.fpr`) builds with `fpr` and needs no window,
GPU or SDK: it drives the real update through the real subscriptions and checks
the walking route through all three maps and back, standing and walking, that a press moves and a release stops, the jump and the ladder,
a slash taking a hit point, three slashes killing (with kill xp and a loot roll), the
XP curve, respawning below the world, loot pickup, a cleared Railworks refilling after
a delay, Station staying empty, the pump machine staying down, hitstop and damage numbers,
the scene's entities, and that the
same seed builds the same level. The window leg builds the app with `qos build`, drives movement and a jump,
then starts Iona's quest and quits. It checks the save on a disposable QOS disk and
reopens that disk to verify that talking to Iona again keeps the existing quest.
Screenshots and `evidence/results.json` are retained.

## How it is put together

`std/game`'s four pure functions, over this game's model:

| file | what it is |
|---|---|
| [src/game.fpr](src/game.fpr) | `init`, `update`, `subs` — the only place the model changes, the only place effects are asked for |
| [src/model.fpr](src/model.fpr) | the model's shape and a new game's starting state |
| [src/world.fpr](src/world.fpr) | one 16 ms frame: movement, ladders, collision, the fight, loot, effects |
| [src/quest.fpr](src/quest.fpr) | Bellroot dialogue, interactions, and the tram restoration |
| [src/enemy.fpr](src/enemy.fpr) | leap, brace and pump core states, plus contact damage |
| [src/scenery.fpr](src/scenery.fpr) | Bellroot shelter, Railworks trestles, and the pump vault |
| [src/progress.fpr](src/progress.fpr) | level thresholds and ability unlocks |
| [src/save.fpr](src/save.fpr) | versioned adventure snapshot and validation |
| [src/level.fpr](src/level.fpr) | the level as data: platforms, ramps, ladders, props, clouds |
| [src/scene.fpr](src/scene.fpr) | `view`'s world: the `Scene` of `Ent`s the GLES walker draws |
| [src/ui.fpr](src/ui.fpr) | `view`'s overlay: the HUD as a `scene2d` tree |
| [src/newstory.fpr](src/newstory.fpr) | the program: view, the cue table, `Run.run` |
| [models/ramp/ramp.fpr](models/ramp/ramp.fpr) | ramp and roof meshes |
| [models/gear/gear.fpr](models/gear/gear.fpr) | ready, wind-up, and strike poses for the sword |

QOS supplies everything with a device: `mods/gamerun` opens the graphics session,
turns its events into this game's messages, performs what `update` asks for (sound
cues, a frame capture, quit) and draws what `view` answers, with `mods/scene2d` for the
HUD and `mods/sfx` for the sounds. There is no copy of QOS's platform code here.

## What is different from the prototype

- **Integer milli.** One world unit is 1000, which is the walker's unit; physics is
  integer arithmetic at a fixed 16 ms tick instead of frame-delta floats, so a replayed
  input file ends in the same state. The prototype's `Math.random()` is a seeded LCG.
- **Slopes and roofs are geometry.** The walker places an entity with
  `translate · rotY · scale`: it cannot tilt a box about z, so a ramp is a wedge mesh
  and a roof a pyramid mesh, scaled into place.
- **No shadows, no per-entity emissive, yaw only.** So a hit flashes the entity's
  colour toward white, the player's head sways instead of rolling, and props read as
  planted without cast shadows.
- **Fog is fixed at 30–78 units** from the camera in the walker. The camera sits
  14 units out so the player and nearby ground are easier to read.
- **Keyboard only.** The prototype's on-screen joystick and buttons are for touch; the
  QOS input drain is keys, wheel and pointer events, and this game subscribes to keys.
- **The houses.** The prototype declared `createHouse` and never planted one; three
  stand behind the play plane here.

See the [port record](docs/2026-11-23-PORT.md) and the
[first-adventure playtest note](docs/2026-11-30-PLAYTEST.md).

## Build tools

`qos.toml` (manifest 2, `kind = "app"`) describes the game. `qos build` compiles it
with the SDK's own compiler, prelude and modules, links the SDK's app-side platform
files and the matching FP-RISC runtime, and writes `build/newstory.qa`. `qos run`
starts the SDK's `qosp-gl`. `sol project.sol build | run | test` only sequences those
commands and the Sol test harness; the project carries no build scripts of its own and
no copy of QOS's platform code.

The game is small, so `qos.toml` sets `optimize = "checks-only"` and
`compiler-memory-mb = 2048`: the optional specialisation, inlining, reuse, vector and
receive-turn optimisations are off, and every type, safety and linearity check stays
on.

## Scripting

Scripts around this project (build, test, release and other tooling) are written in [Sol](https://github.com/hyperswine/fprisc), the scripting language of the FP-RISC toolchain, and run with `sol script.sol`. Write new scripts in Sol only: no new Bash or Python scripts.
