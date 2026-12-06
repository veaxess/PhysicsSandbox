#pragma once
#include <vector>

struct Vec3 {
    double x = 0.0;
    double y = 0.0;
    double z = 0.0;
};

struct AppliedForce {
    int id = 0;
    Vec3 force_n{};
};

struct BallState {
    double x_m = 0.0;
    double y_m = 0.0;
    double z_m = 0.0;
    double diameter_m = 0.20;
    double mass_kg = 1.0;
    double velocity_x_m_s = 0.0;
    double velocity_y_m_s = 0.0;
    double velocity_z_m_s = 0.0;
    int next_force_id = 1;
    std::vector<AppliedForce> applied_forces_n;
};

struct SandboxWorld {
    std::vector<BallState> balls;
};

void add_ball(SandboxWorld& world, double x_m, double y_m, double z_m, double mass_kg = 1.0);

void step_ball(BallState& ball, double dt_s);

int add_force(BallState& ball, Vec3 force_n);

bool remove_force(BallState& ball, int id);

double calculate_speed_m_s(const BallState& ball);

double calculate_drag_magnitude_n(const BallState& ball);

Vec3 calculate_drag_force_n(const BallState& ball);
