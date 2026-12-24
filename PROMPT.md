# The prompt behind Crown & Cart

I used **Codex in Persistent mode** to build this game over several rounds of feedback. The first playable version still looked like an early draft. I wanted to see the terrain rise, the horses move and the castle come down. This is my brief reconstructed as one prompt, including the decisions we made along the way.

To try it from scratch, start in an empty workspace, enable Persistent mode in Codex if available, and paste the block below. The original build used Godot 4.7.2 with matching export templates, a graphics driver, Sound for audio and FFmpeg for video. Expect a different interpretation each time. To run the actual game or reproduce the recorded match, follow the [README](README.md#replay-a-complete-match).

```text
Build me Crown & Cart, an original medieval real-time strategy game. Have fun with it.

I love the rhythm of the first Command & Conquer and Red Alert. I want to start
with a small base, watch the money come in, decide what to build and send an
army across the map. One minute I’m winning at the bridge. The next I hear an
alarm because enemy riders have slipped past me and hit my gold carts.

Give me that feeling with horses, wagons, castles and siege engines. Use
original art, maps, names, interface and sound. No campaign. Just complete,
replayable single-player skirmishes against a computer opponent.

Use Godot 4 and write your own RTS simulation in GDScript. Keep the game rules
independent of input and rendering. Run the simulation at a fixed rate and
interpolate the motion. I want to be able to test a whole match without graphics.

Make the economy visible. Start both sides with a castle, a horse-drawn cart,
two pikemen and an archer. Carts travel to working mines, load gold and haul
it home. Give me reasons to protect the road, build a closer depot or raid the
other lord’s supply line. Let me place buildings, queue troops, set rally
points, cancel orders, repair damage and sell structures. Farms feed the army.
A hall trains infantry, a stable unlocks cavalry and a workshop builds rams
and onagers. Towers defend the approaches. Destroy the rival castle to win.

Make the enemy earn and spend gold under the same rules I do. Give it three
difficulty levels. It should scout, defend its base, replace lost carts,
rebuild, flank me and bring siege engines when it attacks. If I sit still,
it should eventually beat me on every map. Let me see the result and rematch.

Build six maps that change how I play. Give me a river with three crossings,
a snowy mountain pass, a lake with routes around both shores, open farmland
for cavalry, a dense forest with winding roads and a valley under an aqueduct.

Make it feel good to command a whole army. I want drag selection, control
groups, contextual right-click orders, attack-move, queued waypoints and
formations I can turn before committing. Add fog of war, a working minimap,
a production sidebar, alarms, pause, speed controls, save and load.

Be ambitious about the graphics. Use Age of Empires II: Definitive Edition
as a benchmark for detail and readability. Make the world feel alive even
when I’m doing nothing. Give me real 3D terrain with slopes, banks, worn
roads, rippling water and bridges. Let me zoom out to read the battle and
drop the camera to road level to watch it. Keep the action legible in rain,
snow and torchlight.

Show me how things work. A cart’s wheels turn as its horse trots. Its load
changes at the mine. Soldiers plant their feet and archers draw their bows.
Wind catches flags and grass. Buildings go up behind scaffolding. Stones
arc over the line, kick up dust and leave debris. When a castle falls, let
me watch its towers topple and the masonry tumble. Add original music,
ambience and effects that help me tell what’s happening.

Use Persistent mode for the whole build. Start with one playable match,
then keep playing, inspecting and improving it. Don’t call it done because
it launches. Capture the actual game from above and from ground level.
Watch the animations in motion. Fix the awkward poses, flat-looking terrain,
stuck units, unreadable controls and performance problems you find.

Put the project in its own crown-and-cart folder. Write the rule in AGENTS.md
to make small, verified commits and push them frequently to my authorized
remote. Never force-push. Keep working locally if no remote is available.

Test all six maps and all three difficulties. Prove that the AI can win and
that a player can beat it using ordinary orders. Play through the interface,
save mid-construction, reload and finish the game. Give me a repeatable match
script that starts with the normal economy and lets the enemy decide for itself.

Deliver the Godot project, build instructions, tests, desktop and web builds,
screenshots and a downloadable video of one complete match. Make a short MP4
suitable for X. Include an open-source license and the third-party notices.
Tell me what you actually ran, what you only packaged and anything still broken.
```
