# Physics Sandbox

A virtual workbench for DIY physics experiments. Set up a trial, change one condition, and see what happens. C++ runs the simulation; Godot provides the controls and visuals.

## Run locally (Linux x86-64)

Use Godot 4.7, a C++ compiler, and SCons. The project is configured for Godot 4.7; its C++ extension targets the Godot 4.6 API.

From the project root, download the [godot-cpp 10.0.0-stable](https://github.com/godotengine/godot-cpp/releases/tag/10.0.0-stable) bindings on a fresh checkout:

```sh
mkdir -p third_party/godot-cpp
curl -fL https://codeload.github.com/godotengine/godot-cpp/tar.gz/refs/tags/10.0.0-stable -o /tmp/physics-sandbox-godot-cpp.tar.gz
tar -xzf /tmp/physics-sandbox-godot-cpp.tar.gz -C third_party/godot-cpp --strip-components=1
```

Build and import the extension:

```sh
scons -j4 platform=linux target=template_debug
godot --headless --path . --import
```

Open the project in Godot, open `game/sandbox.tscn`, and press **F6** to run that scene. If Godot was open while you rebuilt the extension, restart the editor so it loads the new library.

## Try an experiment: air vs. vacuum

1. With the default world settings, click inside the scene to aim, move with **WASD**, and press **E** to drop a ball. If the arrows are hidden, press **V**. Watch for the cyan drag arrow as the ball falls.
2. Press **Esc** to release the mouse. Open **World settings**, set **Air density** to `0`, and press **Enter** to apply it.
3. Drop another ball from the same height without changing its size or mass. What happens to the drag arrow when there’s no air?

## Project layout

- [`physics/`](physics/) — C++ simulation code. It can be compiled and tested without Godot.
- [`game/`](game/) — Godot scenes, scripts, and assets.
- [`extension/`](extension/) — the bridge that lets Godot call the C++ simulation.
