#include "sandbox_ball.h"
#include "forces.h"

#include <cmath>
#include <cstdint>

#include <godot_cpp/classes/node.hpp>
#include <godot_cpp/core/class_db.hpp>
#include <godot_cpp/variant/dictionary.hpp>

#include <godot_cpp/variant/vector3.hpp>

// Use the simulator's live settings for both the controls and the force overlay.
extern double air_density_kg_m3;
extern double drag_coefficient;
extern double g_m_s2;

namespace godot {

class SandboxBridge : public Node {
    GDCLASS(SandboxBridge, Node)

    static constexpr double step_s = 0.001;

    SandboxWorld world;
    double pending_time_s = 0.0;

protected:
    static void _bind_methods() {
        ClassDB::bind_method(D_METHOD("add_ball_at", "position_m", "mass_kg", "diameter_m"),
                             &SandboxBridge::add_ball_at, DEFVAL(BallState{}.diameter_m));
        ClassDB::bind_method(D_METHOD("get_default_ball_diameter_m"), &SandboxBridge::get_default_ball_diameter_m);
        ClassDB::bind_method(D_METHOD("add_ball_force", "index", "force_n"), &SandboxBridge::add_ball_force);
        ClassDB::bind_method(D_METHOD("remove_ball_force", "index", "id"), &SandboxBridge::remove_ball_force);
        ClassDB::bind_method(D_METHOD("advance", "delta_s"), &SandboxBridge::advance);
        ClassDB::bind_method(D_METHOD("reset_world"), &SandboxBridge::reset_world);
        ClassDB::bind_method(D_METHOD("get_world_settings"), &SandboxBridge::get_world_settings);
        ClassDB::bind_method(D_METHOD("set_world_settings", "gravity_m_s2", "density_kg_m3", "coefficient"),
                             &SandboxBridge::set_world_settings);
        ClassDB::bind_method(D_METHOD("get_ball_center_m", "index"), &SandboxBridge::get_ball_center_m);
        ClassDB::bind_method(D_METHOD("get_ball_diameter_m", "index"), &SandboxBridge::get_ball_diameter_m);
        ClassDB::bind_method(D_METHOD("get_ball_mass_kg", "index"), &SandboxBridge::get_ball_mass_kg);
        ClassDB::bind_method(D_METHOD("get_ball_velocity_m_s", "index"), &SandboxBridge::get_ball_velocity_m_s);
        ClassDB::bind_method(D_METHOD("get_ball_vertical_velocity_m_s", "index"),
                             &SandboxBridge::get_ball_vertical_velocity_m_s);
        ClassDB::bind_method(D_METHOD("get_ball_gravity_y_n", "index"), &SandboxBridge::get_ball_gravity_y_n);
        ClassDB::bind_method(D_METHOD("get_ball_drag_force_n", "index"), &SandboxBridge::get_ball_drag_force_n);
    }

public:
    int64_t add_ball_at(const Vector3& position_m, double mass_kg, double diameter_m) {
        if (!std::isfinite(mass_kg) || mass_kg <= 0.0 ||
            !std::isfinite(diameter_m) || diameter_m <= 0.0) {
            return -1;
        }
        ::add_ball(world, position_m.x, position_m.y, position_m.z, mass_kg);
        world.balls.back().diameter_m = diameter_m;
        return static_cast<int64_t>(world.balls.size()) - 1;
    }

    double get_default_ball_diameter_m() const {
        return BallState{}.diameter_m;
    }

    int add_ball_force(int64_t index, const Vector3& force_n) {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), -1);
        if (!force_n.is_finite()) {
            return -1;
        }
        return ::add_force(world.balls[index], Vec3{force_n.x, force_n.y, force_n.z});
    }

    bool remove_ball_force(int64_t index, int id) {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), false);
        return ::remove_force(world.balls[index], id);
    }

    void advance(double delta_s) {
        // Keep steps at 1 ms even though Godot ticks less frequently.
        pending_time_s += delta_s;
        while (pending_time_s >= step_s) {
            for (BallState& ball : world.balls) {
                ::step_ball(ball, step_s);
            }
            pending_time_s -= step_s;
        }
    }

    void reset_world() {
        world = SandboxWorld{};
        pending_time_s = 0.0;
    }

    Dictionary get_world_settings() const {
        Dictionary settings;
        settings["gravity_m_s2"] = g_m_s2;
        settings["air_density_kg_m3"] = air_density_kg_m3;
        settings["drag_coefficient"] = drag_coefficient;
        return settings;
    }

    bool set_world_settings(double gravity_m_s2, double density_kg_m3, double coefficient) {
        if (!std::isfinite(gravity_m_s2) || gravity_m_s2 < 0.0 ||
            !std::isfinite(density_kg_m3) || density_kg_m3 < 0.0 ||
            !std::isfinite(coefficient) || coefficient < 0.0) {
            return false;
        }
        g_m_s2 = gravity_m_s2;
        air_density_kg_m3 = density_kg_m3;
        drag_coefficient = coefficient;
        return true;
    }

    Vector3 get_ball_center_m(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), Vector3());
        const BallState& ball = world.balls[index];
        return Vector3(ball.x_m, ball.y_m, ball.z_m);
    }

    double get_ball_diameter_m(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), 0.0);
        return world.balls[index].diameter_m;
    }

    double get_ball_mass_kg(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), 0.0);
        return world.balls[index].mass_kg;
    }

    Vector3 get_ball_velocity_m_s(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), Vector3());
        const BallState& ball = world.balls[index];
        return Vector3(ball.velocity_x_m_s, ball.velocity_y_m_s, ball.velocity_z_m_s);
    }

    double get_ball_vertical_velocity_m_s(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), 0.0);
        return world.balls[index].velocity_y_m_s;
    }

    double get_ball_gravity_y_n(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), 0.0);
        return -calculate_force_g_n(world.balls[index].mass_kg, g_m_s2);
    }

    Vector3 get_ball_drag_force_n(int64_t index) const {
        ERR_FAIL_INDEX_V(index, static_cast<int64_t>(world.balls.size()), Vector3());
        const Vec3 drag = calculate_drag_force_n(world.balls[index]);
        return Vector3(drag.x, drag.y, drag.z);
    }
};

void register_sandbox_bridge() {
    GDREGISTER_RUNTIME_CLASS(SandboxBridge);
}

}
