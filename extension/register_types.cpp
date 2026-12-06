#include <godot_cpp/core/defs.hpp>
#include <godot_cpp/godot.hpp>

namespace godot {

void register_sandbox_bridge();

}

namespace {

void initialize_physics_sandbox(godot::ModuleInitializationLevel level) {
    if (level != godot::MODULE_INITIALIZATION_LEVEL_SCENE) {
        return;
    }
    godot::register_sandbox_bridge();
}

void uninitialize_physics_sandbox(godot::ModuleInitializationLevel) {}

}

extern "C" GDExtensionBool GDE_EXPORT physics_sandbox_init(
    GDExtensionInterfaceGetProcAddress get_proc_address,
    GDExtensionClassLibraryPtr library,
    GDExtensionInitialization* initialization) {
    godot::GDExtensionBinding::InitObject init(get_proc_address, library, initialization);
    init.register_initializer(initialize_physics_sandbox);
    init.register_terminator(uninitialize_physics_sandbox);
    init.set_minimum_library_initialization_level(godot::MODULE_INITIALIZATION_LEVEL_SCENE);
    return init.init();
}
