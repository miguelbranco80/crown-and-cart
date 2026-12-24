# Crown & Cart

A single-player medieval real-time strategy game for Godot 4.7.2. Lead the blue castle in a standalone skirmish against a rival lord. Protect the carts that bring gold through your gates and destroy the red castle to win.

[Download the game](https://github.com/miguelbranco80/crown-and-cart/releases/tag/v2.0.0) · [Watch a match](https://github.com/miguelbranco80/crown-and-cart/raw/refs/heads/downloads/Crown-and-Cart-X.mp4) · [Read the reconstructed prompt](PROMPT.md)

![A blue army at the middle bridge in Three Fords](docs/battle.png)

## Your first skirmish

Use a mouse and keyboard. Open the desktop executable, or open `project.godot` in Godot 4.7.2 and press F5. For a command-line start, run these commands in the project folder.

```sh
godot --headless --import
godot
```

1. Choose **Three Fords** and **Squire**, then **Begin Skirmish**. Your first cart sets off for a mine automatically.
2. Place a **Hall** on open ground near your castle. Open **Train** and buy another cart. When the Hall opens, train a few pikemen to guard the mining road. Add archers behind them.
3. Build a **Farm** as you approach the unit limit. A **Stable** gives you riders for raiding and unlocks the **Works**. Send rams up front to batter the gates. Onagers can lob stones over defenders from beyond tower range. Keep them behind your line as they cannot fire at close range.
4. Press **F** to select your fighters. Use **Q** then click beyond a bridge to fight your way across. Right-click the red castle to concentrate your attack. Press **V** if the alarm sounds back home.

![A working settlement with windmills, horse carts, stables and siege works](docs/town.png)

## Choose a battlefield

| Map | What to watch |
| --- | --- |
| Three Fords | The broad center bridge draws the armies together. Two narrow crossings let raiders slip past. |
| The Wolf's Pass | A snow-covered ridge funnels troops into a central gap. Riders can circle either end. |
| Ambermere | The lake separates the northern and southern mining roads. Scout both. |
| The Long March | A ruined abbey overlooks open fields with room to turn a formation. |
| Blackwood | Two winding roads lead around the trees. Look for carts on the far bend. |
| King's Road | Five arches carry an aqueduct over the road. Guard the lanes between the piers. |

**Squire** gives you more time to build. **Knight** raids with cavalry and brings siege engines. **Baron** attacks sooner and more often. Your opponent pays for construction, repairs and troops from its own economy. You can cut off its income by intercepting carts.

The enemy castle is marked from the start. Other enemies disappear when they leave your scouts’ sight. Dark ground is unexplored. Dim ground has been scouted but is currently unwatched.

## Economy and combat

- A cart carries 75 gold per trip. Each mine starts with 4,500 gold. Carts seek another mine when one runs dry. Place a Depot to shorten the return trip. Right-click a mine with a cart selected to reassign it. With your castle selected, the same order assigns future carts.
- Build near a finished friendly structure. Cancel a construction site for 80% back. Selling a finished structure returns up to half its price, depending on health. Repairs cost 3 gold per 12 health. The castle cannot be sold.
- Your castle supports 12 units. Each farm adds 10, up to a total of 60. A unit in training reserves a spot. Each production building accepts five orders. Select it to cancel its last order for a refund or right-click to set a rally point.
- Pikemen deal double damage to riders. Riders can run down archers and carts. Rams resist arrows. Onagers throw stones that hit an area after a short flight. A scattered formation gives the stones fewer targets.
- **Space** opens the pause menu. Use **Save game** before leaving. One local slot stores the current battle, opponent, camera, scouted ground, orders, groups and selection. **Continue skirmish** resumes it from the title. Browser saves belong to the current browser profile and site. Clearing site data removes them.

## Orders and camera

| Input | Action |
| --- | --- |
| Left-click or drag | Select a unit, structure or group |
| Double-click a unit | Select the same troop type in view |
| Shift-click | Change selection, repeat placement or train up to five troops |
| Click a selected troop portrait / Shift-click | Keep only that type / remove it |
| Right-click | Move, attack, gather, set a rally point or cancel placement. Look for crossed swords, a pickaxe or a flag on the pointer. |
| Shift + right-click | Queue another stop on the route |
| Right-drag on open ground | Preview the line and choose which way troops face |
| T | Cycle ranks, spread and wedge, including during a drag |
| Q then left-click / X | Attack-move / hold position |
| Ctrl + 0–9 / number / double-tap | Store a group / recall it / center on it |
| F / H / V | Select all fighters / home castle / last alarm |
| WASD, arrow keys or middle drag | Pan |
| Wheel | Zoom at the cursor |
| Z and C / Page Up and Page Down | Rotate / tilt |
| Alt + middle drag / R | Orbit / reset camera angles |
| Minimap | Click or drag to pan, right-click to order |
| Tab / speed button | Switch Build and Train / cycle 1×, 1.5× and 2× |
| Space / Esc | Pause or resume. Esc first cancels a pending order |
| F1 / F2 | Field guide / photo mode |
| F3 / L | Cycle graphics quality / change battlefield lighting |
| F5 / F9 / F11 | Desktop save / load / fullscreen |

### See the battle from the road

Press **F2** during play. **P** changes to a perspective lens and **Space** freezes the action. Use the wheel, **Z** and **C**, and **Page Down** to get close to the ground. Press **Esc** to return to command. Photo mode hides the interface and disables orders.

The desktop game starts on **High** with an animated title, water reflections, soft light and antialiasing. The Web build starts on **Light** with a still title. Select **Audio & graphics** to change the preset, lighting, weather, music and effects. **Storm** brings snow to the mountain pass and rain elsewhere. Weather and light do not change the combat rules.

![Mounted riders passing a ruined stone arch on The Long March](docs/charge.png)

## Development

Crown & Cart was built with **Codex in Persistent mode**. [PROMPT.md](PROMPT.md) combines the original request and later feedback into one prompt you can try in a fresh workspace.

For a source-only checkout, skip the separate branch containing the large release downloads.

```sh
git clone --single-branch --branch main https://github.com/miguelbranco80/crown-and-cart.git
cd crown-and-cart
```

The custom GDScript simulation advances at 10 ticks per second. Godot handles the window, input, rendering, audio and platform exports.

- `engine/match.gd` handles orders, production, combat, gold and victory. `engine/rules.gd` contains the costs and unit statistics.
- `engine/land.gd` builds the maps and caches reverse flood fields for routing. `engine/formation.gd` assigns units to positions by role. `engine/lord.gd` controls the rival. `engine/archive.gd` validates saves.
- `art/` builds the three-dimensional scenery, props, soldiers, horses and machinery. It also handles character poses, weather, water, lighting and destruction.
- `main.gd` connects player input to the simulation. `view/` handles the interface, fog of war, player settings and audio.

Run `./tests/run.sh` for the headless suite, including victory and defeat, AI raids, pathfinding, simulation saves, projectile timing, animation contacts and camera projection. Set `GODOT` to your Godot executable if it is outside PATH.

With the matching Godot 4.7.2 export templates installed, run `./build.sh` for every platform or `./build.sh Linux Web` for a subset. Builds appear under `build/`. The Web target is single-threaded and needs WebGL 2. Serve it over HTTP with `python3 -m http.server 3000 --directory build/web` and open <http://localhost:3000>. The Windows build is unsigned. The universal macOS build is ad hoc signed and has no notarization. With Python 3.6 or newer available, the build also checks the macOS property lists, executable permissions, processor architectures and game pack header.

### Render assets and footage

The project includes the portraits, title background and minimaps. The ground uses a seamless texture baked by `godot --headless --script tools/soil.gd`. After changing models or terrain, regenerate the previews with a graphics driver, then reimport.

```sh
godot --audio-driver Dummy --script tools/portraits.gd
godot --audio-driver Dummy --script tools/poster.gd
godot --audio-driver Dummy --script tools/survey.gd
godot --headless --import
```

Capture a sequence of in-engine screenshots with `godot --script tools/showcase.gd -- --sample`. For a 24 fps movie, create `build/showcase/` first and run the following command.

```sh
godot --fixed-fps 24 --write-movie build/showcase/game.png --script tools/showcase.gd
```

The movie tool records frames and a WAV. It uses normal construction orders, then places armies for the battle shots and runs the game simulation. The separate `tools/charge.gd` follows five riders. `tools/delivery.gd` follows the first cart of a new match at normal game speed.

### Replay a complete match

Run `godot --headless --script tools/skirmish.gd` to simulate a Three Fords game against the Knight AI. Blue starts with the regular units and gold. Its script buys troops as income arrives, orders a march to the bridge and targets the castle. Red makes its own decisions. The script checks that the blue victory arrives on tick 1,465 in this version.

To record it, use a graphics driver and an empty output folder. The match plays at four times normal speed. The camera follows the army, then returns to normal speed for the castle collapse.

```sh
mkdir -p build/skirmish
godot --fixed-fps 24 --write-movie build/skirmish/clip.png --script tools/skirmish.gd
```

Use `godot --script tools/skirmish.gd -- --sample` to save selected frames instead.

## License and credits

The original Crown & Cart code, artwork, [audio](audio/README.md) and documentation are available under the [MIT License](LICENSE.txt). This includes the original project files in [version 2.0.0](https://github.com/miguelbranco80/crown-and-cart/releases/tag/v2.0.0). Keep the copyright and license notice with copies and substantial portions of the project.

Cinzel is distributed under the [SIL Open Font License 1.1](fonts/CINZEL-LICENSE.txt). Engine builds include [Godot](licenses/GODOT.txt) and [third-party components](licenses/THIRD-PARTY.txt) under their own licenses. Keep those notices when redistributing builds.

See [AGENTS.md](AGENTS.md) for the development workflow.
