
#include <iostream>
#include <omp.h>
using namespace std;

int main()
{
    #pragma omp parallel
    {
        #pragma omp for nowait
        for (int i = 0; i < 8; i++)
        {
            printf("First loop: Thread %d, i = %d\n",
                   omp_get_thread_num(), i);
        }

        #pragma omp critical
        {
            printf("Thread %d continues without waiting\n",
                   omp_get_thread_num());
        }
    }

    return 0;
}
