# Crown & Cart

A single-player, real-time medieval strategy game built with Godot 4.7.2 and a custom GDScript simulation. Each match is a fresh skirmish. Command the blue castle, intercept the red lord’s gold carts and bring down the rival keep.

![A fight over the middle bridge in Three Fords](docs/battle.png)

## Start playing

Open `project.godot` in Godot 4.7.2 and press F5. Alternatively, run these commands in the project folder.

```sh
godot --headless --import
godot
```

For a first match, choose **Three Fords** and **Squire**. Your first cart starts working immediately. Click **Hall** in the Build tab and place it on open ground near your castle. Use **Train** to buy a second cart and a few pikemen. Guard the route from the gold mine to your gate.

A Stable unlocks the siege Works. Send rams against the enemy castle with pikemen to protect them and archers behind. Press **F** to select your fighters, then right-click the red castle on the minimap for a direct assault. To fight enemies along the way, press **Q** and click a destination instead.

![A blue settlement with a stable, mill, towers and siege works](docs/town.png)

## The battlefield

| Map | Tactical feature |
| --- | --- |
| Three Fords | A wide central bridge and two narrow river crossings |
| The Wolf's Pass | A central gap through the mountain ridge and two distant flank routes |
| Ambermere | A lake divides the armies between northern and southern roads |
| The Long March | Open plains with room for cavalry to bypass defenses |

**Squire** gives you more time to prepare. **Knight** sends riders to raid your mines. **Baron** has the fastest deployment, sends more raiders and repairs a damaged castle. The rival pays the same costs and uses the same build times, supply rules and mines as you.

The enemy castle location is always known. Other enemy units and structures disappear outside friendly vision. Dark terrain is unexplored. Dim terrain has been scouted but is currently unwatched.

## Economy and army

- Carts haul 75 gold per trip to a castle or depot. Each mine holds 4,500 gold. Carts seek another mine when one runs dry. With the castle selected, right-click a mine to assign future carts. Right-click open land to clear the assignment.
- Halls train pikemen and archers. Pikemen counter riders, riders chase archers and carts, and rams resist arrows. Towers shoot automatically.
- Build near a completed friendly building. Click a construction site to cancel for 80% back. Selling a finished structure returns up to half its price depending on remaining health. Repairs cost 3 gold per 12 health. Your castle cannot be sold.
- The castle supports 12 units. Each farm adds 10 up to a maximum of 60. A unit in training reserves a spot. Each production building holds up to five orders. Select the building to cancel the last order for a refund.

## Controls

| Input | Action |
| --- | --- |
| Left-click or drag | Select a building, unit or group |
| Shift-click | Toggle a unit, repeat construction or queue up to five troops |
| Right-click | Move, attack, gather at a mine or set a production rally point |
| Right-click during placement | Cancel placement |
| Q, then left-click | Attack-move |
| X / F | Hold position / select all fighters |
| Ctrl + 0–9 / 0–9 | Save / recall a control group |
| WASD, arrows, middle drag | Pan |
| Wheel / H | Zoom at the cursor / return to base |
| Minimap | Click or drag to pan, right-click to order |
| Tab | Switch Build and Train |
| Space / Esc | Pause or resume. Esc cancels a pending order first |
| F1 / F11 | Field guide / desktop fullscreen |
| Speed button | Cycle 1×, 1.5× and 2× |

The pause screen offers sound, music, restart and return to menu. Leaving a match discards it.

## Development

The fixed-step engine in `engine/match.gd` advances at 10 ticks per second. It owns actors, orders, construction, gold, combat, collision separation and the victory condition. `engine/land.gd` builds the maps and caches reverse flood fields. Formations share long routes before separating into individual slots. `engine/lord.gd` handles the opponent and `engine/rules.gd` contains the balance data.

Godot handles the window, input, audio and rendering. `main.gd` bridges the simulation and player controls. `view/` contains the original drawn miniatures, terrain, visibility mask, interface and synthesized soundtrack. The bundled DejaVu font is distributed under [its license](fonts/LICENSE.txt).

Run the headless tests with `./tests/run.sh`. They cover the four maps, formation traffic, resource hauling, construction and cancellation, input, enemy raids, and victories for both sides. Set `GODOT` to the path of your Godot executable if it is not on PATH.

Install the matching Godot export templates and run `./build.sh` for all platforms or `./build.sh Linux Web` for a subset. Outputs go to `build/`. The Web target is single-threaded and requires a WebGL 2 browser. Serve it over HTTP, for example with `python3 -m http.server 3000 --directory build/web`, then open http://localhost:3000. The Windows build is unsigned and the universal macOS build is ad hoc signed without notarization.

See [AGENTS.md](AGENTS.md) for the small-commit workflow.
