ARGUMENTS.setdefault("build_profile", File("extension/build_profile.json").abspath)
env = SConscript("third_party/godot-cpp/SConstruct", {"api_version": "4.6"})
env.Append(CPPPATH=["c++"])

sources = [
    env.SharedObject("extension/bin/sandbox_bridge", "extension/sandbox_bridge.cpp"),
    env.SharedObject("extension/bin/sandbox_ball", "c++/sandbox_ball.cpp"),
    env.SharedObject("extension/bin/forces", "c++/forces.cpp"),
]

registration_env = env.Clone()
if File("c++/drop_simulation.h").exists() and File("c++/drop_simulation.cpp").exists():
    registration_env.Append(CPPDEFINES=["PHYSICS_SANDBOX_HAS_DROP"])
    sources += [
        env.SharedObject("extension/bin/drop_probe", "extension/drop_probe.cpp"),
        env.SharedObject("extension/bin/drop_simulation", "c++/drop_simulation.cpp"),
    ]
else:
    print("Drop experiment sources not present; building the sandbox only.")
sources.append(registration_env.SharedObject("extension/bin/register_types", "extension/register_types.cpp"))

library = env.SharedLibrary(
    "extension/bin/libphysics_sandbox" + env["suffix"] + env["SHLIBSUFFIX"],
    source=sources,
)
Default(library)
