#include "sandbox_ball.h"
#include "forces.h"
#include <cmath>
#include <algorithm>

double air_density_kg_m3 = 1.225;
double drag_coefficient = 0.47;
double g_m_s2 = 9.807;

void spawn_ball(BallState& ball, double x_m, double y_m, double z_m) {
    ball.x_m = x_m;
    ball.y_m = y_m;
    ball.z_m = z_m;

    ball.velocity_y_m_s = 0.0;
}

void add_ball(SandboxWorld& world, double x_m, double y_m, double z_m, double mass_kg) {
    BallState ball;
    spawn_ball(ball, x_m, y_m, z_m);
    ball.mass_kg = mass_kg;
    world.balls.push_back(ball);
}

int add_force(BallState& ball, Vec3 force_n) {
    const int id = ball.next_force_id;
    ++ball.next_force_id;
    ball.applied_forces_n.push_back(AppliedForce{id, force_n});
    return id;
}

bool remove_force(BallState& ball, int id) {
    auto& forces = ball.applied_forces_n;

    for (auto it = forces.begin(); it != forces.end(); ++it) {
        if (it->id == id) {
            forces.erase(it);
            return true;
        }
    }

    return false;
}

double calculate_speed_m_s(const BallState& ball) {
    return std::hypot(ball.velocity_x_m_s, ball.velocity_y_m_s, ball.velocity_z_m_s);
}

double calculate_drag_magnitude_n(const BallState& ball) {
    const double radius_m = ball.diameter_m / 2.0;
    const double frontal_area_m2 = 3.14159 * radius_m * radius_m;
    return calculate_force_d_n(air_density_kg_m3, drag_coefficient, frontal_area_m2, calculate_speed_m_s(ball));
}

Vec3 calculate_drag_force_n(const BallState& ball) {
    double speed_m_s = calculate_speed_m_s(ball);
    if (speed_m_s == 0) {
        return Vec3{};
    }
    double drag_magnitude_n = calculate_drag_magnitude_n(ball);
    Vec3 drag{};
    drag.x = -drag_magnitude_n * (ball.velocity_x_m_s / speed_m_s);
    drag.y = -drag_magnitude_n * (ball.velocity_y_m_s / speed_m_s);
    drag.z = -drag_magnitude_n * (ball.velocity_z_m_s / speed_m_s);
    return drag;
}

void step_ball(BallState& ball, double dt_s) {
    const double radius_m = ball.diameter_m / 2.0;
    const double force_g_n = calculate_force_g_n(ball.mass_kg, g_m_s2);
    const Vec3 drag_n = calculate_drag_force_n(ball);

    Vec3 applied_n{};
    for (const AppliedForce& applied : ball.applied_forces_n) {
        const Vec3& force_n = applied.force_n;
        applied_n.x += force_n.x;
        applied_n.y += force_n.y;
        applied_n.z += force_n.z;
    }

    const double force_y_without_floor_n = applied_n.y + drag_n.y - force_g_n;
    double support_n = 0.0;

    if (ball.y_m <= radius_m && ball.velocity_y_m_s == 0.0) {
        support_n = std::max(0.0, -force_y_without_floor_n);
    }

    ball.velocity_x_m_s += ((applied_n.x + drag_n.x) / ball.mass_kg) * dt_s;
    ball.velocity_y_m_s += ((force_y_without_floor_n + support_n) / ball.mass_kg) * dt_s;
    ball.velocity_z_m_s += ((applied_n.z + drag_n.z) / ball.mass_kg) * dt_s;

    ball.x_m += ball.velocity_x_m_s * dt_s;
    ball.y_m += ball.velocity_y_m_s * dt_s;
    ball.z_m += ball.velocity_z_m_s * dt_s;

    if (ball.y_m <= radius_m) {
        ball.y_m = radius_m;
        ball.velocity_y_m_s = 0.0;

        const double sliding_speed_m_s = std::hypot(ball.velocity_x_m_s, ball.velocity_z_m_s);
        const double sliding_friction = 0.3;

        if (sliding_speed_m_s > 0.0 && dt_s > 0.0) {
            const double max_friction_n = sliding_friction * support_n;
            const double stop_force_n = ball.mass_kg * sliding_speed_m_s / dt_s;
            const double friction_n = std::min(max_friction_n, stop_force_n);

            const Vec3 friction_force_n{
                -friction_n * (ball.velocity_x_m_s / sliding_speed_m_s),
                0.0,
                -friction_n * (ball.velocity_z_m_s / sliding_speed_m_s)
            };

            ball.velocity_x_m_s += (friction_force_n.x / ball.mass_kg) * dt_s;
            ball.velocity_z_m_s += (friction_force_n.z / ball.mass_kg) * dt_s;
        }
    }
}
