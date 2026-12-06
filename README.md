# Physics Sandbox

## C++ bridge for Godot 4.6 (Linux x86-64)

This project uses [godot-cpp 10.0.0-stable](https://github.com/godotengine/godot-cpp/releases/tag/10.0.0-stable) and SCons. The downloaded bindings and build output stay local. On a fresh copy, download the bindings from the project root:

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

The sandbox builds on its own. If `c++/drop_simulation.cpp` and `c++/drop_simulation.h` are also present, the build includes the older `drop_experiment.tscn` demo. In that demo, a 1 kg, 20 cm sphere starts falling automatically from a centre height of 10 m. One Godot unit is one metre.

Walk with **WASD**. Click inside the game to look around with the mouse, and press **Esc** to release the cursor. Walking off the platform returns you to the starting spot.

After rebuilding the extension, restart an open editor so it loads the new library.

## Sandbox spawn tool

Open `sandbox.tscn` and press **F6**. The blue preview follows your aim 2 metres in front of the camera. Each press of **E** releases a new ball from rest there. The balls fall independently and stop moving vertically at the C++ floor plane (`y = 0`) without bouncing or colliding with one another. The platform has a 1 m grid with heavier 5 m lines and colored X/Z axes. The floor model does not check the platform edges.

To change the next ball, press **Esc** to release the cursor, edit **Next ball mass (kg)** or **Diameter (cm)** in the bottom-left panel, and press **Enter**. The blue preview shows the selected diameter. Click back into the scene to aim and press **E**. The fields accept 0.01–1,000 kg and 1–200 cm; they do not change balls you already spawned.

`SandboxBridge` creates the ball with the requested centre, mass, and diameter and calls C++ `step_ball()` for each ball in 1 ms increments. Godot draws the centres and diameters reported by C++; it does not apply forces or resolve collisions for the balls.

**Lab controls:** Press **P** to pause or resume the balls without freezing player movement. While paused, press **`.`** to advance one Godot physics tick at normal speed, still using 1 ms C++ steps. **T** cycles normal, quarter, and tenth speed. You can spawn multiple balls while paused, then resume to release them together. **I** cycles the inspected ball; **R** clears the balls without moving you or changing your settings.

Press **G** or click **World settings** to adjust gravity, air density, and the sphere’s drag coefficient. Press **Enter** to commit a typed value. Changes apply to all balls, including ones already in motion. Set air density to `0` for a vacuum, or gravity to `0` to remove gravity. **Reset defaults** restores the simulation values loaded when the scene started. Clearing balls with **R** leaves these settings alone. Gravity goes up to 100 m/s², air density to 20 kg/m³, and the drag coefficient to 5. Very light, large balls under strong pushes or high drag can expose stability limits in the fixed-step model.

**Force tool:** Select a ball with **I**, aim the camera in the direction you want it to move, and hold **F**. The push acts through the ball’s centre. Its direction and strength are set when you start holding **F**. To set the strength in newtons, press **Esc**, edit the **Push (N)** field (0.1–500 N), then click back into the scene. Let go of **F** to remove the tool’s push without resetting velocity. Switching balls, opening world settings, clearing the scene, or losing window focus also stops the push. The floor does not add sideways friction, but air drag slows the ball in whichever direction it’s moving.

Press **V** to toggle the arrows. The purple striped arrow shows velocity: it points where the ball is moving, grows with speed, and is hidden at rest. It starts at the ball’s leading surface and uses a different scale from the force arrows. Green shows the force tool’s active push. Red gravity arrows start at each ball’s centre. Cyan drag arrows start at the surface facing the airflow, point against the ball’s motion, and disappear when drag is zero. The inspector shows the marked ball’s mass, diameter, centre height, velocity, speed, signed gravity (positive is up), and drag strength. Arrow lengths have a minimum and maximum for readability. The floor stop does not calculate a contact force, so there is no floor-force arrow.

## Physics check: free fall without air

This check drops a 20 cm sphere from rest with its centre at 10 m and sets the air density to zero. Its centre travels 9.90 m before touching the floor, so the expected time is `sqrt(2 * 9.90 / 9.81)`. The program calls the same C++ simulation as Godot and checks that the landing time is within one 1 ms step of that prediction.

If you have the original `c++/check_free_fall.cpp` and drop simulation sources, run this from the project root (Godot and SCons are not needed):

```sh
g++ -std=c++17 -Wall -Wextra c++/check_free_fall.cpp c++/drop_simulation.cpp -o /tmp/physics-sandbox-check
/tmp/physics-sandbox-check
```
