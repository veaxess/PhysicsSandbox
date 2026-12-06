#include "drop_simulation.h"

#include <godot_cpp/classes/node.hpp>
#include <godot_cpp/core/class_db.hpp>

#include <godot_cpp/variant/string.hpp>
#include <godot_cpp/variant/utility_functions.hpp>

namespace {

constexpr double step_s = 0.001;
constexpr double mass_kg = 1.0;
constexpr double diameter_m = 0.20;
constexpr double radius_m = diameter_m / 2.0;
constexpr double force_g_n = mass_kg * 9.81;
constexpr double air_density_kg_m3 = 1.225;
constexpr double drag_coefficient = 0.47;
constexpr double frontal_area = 3.14 * (diameter_m * diameter_m) / 4.0;

}

namespace godot {

class DropProbe : public Node {
    GDCLASS(DropProbe, Node)

    DropState drop;
    double pending_time_s = 0.0;

protected:
    static void _bind_methods() {
        ClassDB::bind_method(D_METHOD("advance", "delta_s"), &DropProbe::advance);
        ClassDB::bind_method(D_METHOD("get_height_m"), &DropProbe::get_height_m);
        ClassDB::bind_method(D_METHOD("get_diameter_m"), &DropProbe::get_diameter_m);
        ClassDB::bind_method(D_METHOD("get_clearance_m"), &DropProbe::get_clearance_m);
        ClassDB::bind_method(D_METHOD("get_elapsed_s"), &DropProbe::get_elapsed_s);
    }

public:
    void _ready() override {
        UtilityFunctions::print("Starting height: ", String::num(drop.position_m).trim_suffix(".0"), " m");
    }

    void advance(double delta_s) {
        if (get_clearance_m() <= 0.0) {
            return;
        }

        // Carry leftover time forward so Godot can keep the same 1 ms steps as the terminal.
        pending_time_s += delta_s;
        while (pending_time_s >= step_s && get_clearance_m() > 0.0) {
            step_drop(drop, step_s, radius_m, mass_kg, force_g_n,
                      air_density_kg_m3, drag_coefficient, frontal_area);
            pending_time_s -= step_s;
        }
    }

    double get_height_m() const {
        return drop.position_m;
    }

    double get_diameter_m() const {
        return diameter_m;
    }

    double get_clearance_m() const {
        return drop.position_m - radius_m;
    }

    double get_elapsed_s() const {
        return drop.elapsed_s;
    }
};

void register_drop_probe() {
    GDREGISTER_RUNTIME_CLASS(DropProbe);
}

}
