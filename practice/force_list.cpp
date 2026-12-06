#include <iostream>
#include <vector>

struct Push {
    int id;
    double force_x_n;
};

int main() {
    std::vector<Push> pushes = {
        {1, 10.0},
        {2, -3.0},
    };

    std::cout << "Pushes in the list: " << pushes.size() << '\n';

    for (auto it = pushes.begin(); it != pushes.end(); ++it) {
        if (it->id == 1) {
            pushes.erase(it);
            break;
        }
    }
    std::cout << pushes[0].id << "\n";
}
