#include <iostream>
#include <omp.h>

int main() {
    int n = 1000000;
    long long sum = 0;

    double start = omp_get_wtime();

    #pragma omp parallel for reduction(+:sum)
    for (int i = 1; i <= n; i++) {
        sum += i;
    }

    double end = omp_get_wtime();

    std::cout << "Sum = " << sum << std::endl;
    std::cout << "Threads available = " << omp_get_max_threads() << std::endl;
    std::cout << "Time = " << end - start << " seconds" << std::endl;

    return 0;
}