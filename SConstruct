ARGUMENTS.setdefault("build_profile", File("extension/build_profile.json").abspath)
env = SConscript("third_party/godot-cpp/SConstruct", {"api_version": "4.6"})
env.Append(CPPPATH=["physics"])

sources = [
    env.SharedObject("extension/bin/sandbox_bridge", "extension/sandbox_bridge.cpp"),
    env.SharedObject("extension/bin/sandbox_ball", "physics/sandbox_ball.cpp"),
    env.SharedObject("extension/bin/forces", "physics/forces.cpp"),
    env.SharedObject("extension/bin/register_types", "extension/register_types.cpp"),
]

library = env.SharedLibrary(
    "extension/bin/libphysics_sandbox" + env["suffix"] + env["SHLIBSUFFIX"],
    source=sources,
)
Default(library)
