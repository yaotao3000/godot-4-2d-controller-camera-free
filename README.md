# Godot 4 Top-Down Controller & Follow Camera (MIT)
Breakwater Wayfinder is a runnable Godot 4.6 example with top-down movement, sliding collisions, a limited follow camera, and geometric placeholder art.
The illustrated [2D Controller & Camera Kit](https://yaotao3000.itch.io/input-prompt-icons) is $2.94 on sale ($4.90 regular). The [eight-system bundle](https://itch.io/s/230500/small-hours-godot-46-systems-launch-sale) costs $14.90 through 00:00 on Dec 20, 2026 Beijing time (16:00 UTC on Dec 19).

![Godot 4.6 running Breakwater Wayfinder as the camera follows the courier through the obstacle course](docs/breakwater-wayfinder.gif)

## Run it

Extract the [v1.0.0 release ZIP](https://github.com/yaotao3000/godot-4-2d-controller-camera-free/releases/tag/v1.0.0), import `project.godot` in Godot 4.6 Standard, and press **F5**.

- Walk with the arrows. Hold two directions to check diagonal movement. Approach the first shed diagonally and keep moving along the wall.
- Stand near each numbered post and press **Enter** to stamp it. After all three stamps, **Enter** restarts the route.
- Press **Z** or click the zoom control to switch between 1× and 1.4×. Walk toward an edge to see where the camera stops following.

## Reuse the controller

Instance [wayfinder/walker.tscn](wayfinder/walker.tscn) in a level with collision bodies. The root uses a circular collision shape and Floating motion mode. The four export fields name the input actions, so you can bind arrows, WASD or a controller in your own Input Map.

Call `configure_camera(Rect2i(...))` with the level's world-space rectangle. Its sibling obstacles limit the character while `Camera2D` limits the visible view. The demo uses a 1720×1020 map, physics-timed position smoothing and two zoom levels. Call `reset_smoothing()` after setting a new player position for a level transition or restart.

Run `godot --headless --path . --script res://tests/acceptance.gd` after import to check movement, wall slide, camera limits, zoom and route restart.

## License and disclosure

The [MIT license](LICENSE) covers the code, scenes, procedural geometry, documentation and captures. The top-down controller adapts Small Hours' R5 GDScript. Codex assisted the adaptation, test code, documentation and recording. The player and level are drawn with lines and shapes in GDScript, and the documentation shows the running Godot 4.6 project.
