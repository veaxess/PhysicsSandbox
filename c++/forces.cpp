#include "forces.h"

double calculate_force_g_n(double mass_kg, double g_m_s2) {
    return mass_kg * g_m_s2;
}

double calculate_force_d_n(double air_density_kg_m3, double drag_coefficient, double frontal_area_m2, double velocity_y_m_s) {
    return 0.5 * air_density_kg_m3 * drag_coefficient * frontal_area_m2 * velocity_y_m_s * velocity_y_m_s;
}
