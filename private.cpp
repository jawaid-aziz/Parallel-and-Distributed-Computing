
#include <iostream>
#include <omp.h>
using namespace std;

int main()
{
    int value;
    int arr[5];

    omp_set_num_threads(4);

    #pragma omp parallel shared(value, arr)
    {
        #pragma omp single
        {
            value = 5;

            cout << "Value initialized by thread: "
                 << omp_get_thread_num() << endl;
        }

        #pragma omp for
        for (int i = 0; i < 5; i++)
        {
            arr[i] = value * (i + 1);
        }
    }

    cout << "\nArray Elements:\n";

    for (int i = 0; i < 5; i++)
    {
        cout << "arr[" << i << "] = "
             << arr[i] << endl;
    }

    return 0;
}
