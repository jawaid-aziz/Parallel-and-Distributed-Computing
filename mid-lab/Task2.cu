
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <cuda_runtime.h>
using namespace std;

#define N 60

// GPU Kernel
__global__ void computeHistogram(
    int *dA, int *dB1, int *dB2,
    int *dB3, int *dB4)
{
    int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < N) {
        int value = dA[i];

        if (value >= 10 && value <= 31)
            atomicAdd(dB1, 1);

        else if (value >= 32 && value <= 54)
            atomicAdd(dB2, 1);

        else if (value >= 55 && value <= 76)
            atomicAdd(dB3, 1);

        else if (value >= 77 && value <= 99)
            atomicAdd(dB4, 1);
    }
}

int main() {
    srand(time(0));

    // Step 1: Allocate CPU memory
    int *hA = new int[N];

    // Step 2: Initialize host counters
    int hB1 = 0, hB2 = 0, hB3 = 0, hB4 = 0;

    // Step 3: Generate random values
    for (int i = 0; i < N; i++) {
        hA[i] = 10 + rand() % 90;
    }

    // Step 4: Allocate GPU memory
    int *dA, *dB1, *dB2, *dB3, *dB4;

    #define CHECK(call) do { \
        cudaError_t err = (call); \
        if (err != cudaSuccess) { \
            cerr << "CUDA Error: " \
                 << cudaGetErrorString(err) << endl; \
            exit(1); \
        } \
    } while (0)

    CHECK(cudaMalloc((void**)&dA, N * sizeof(int)));
    CHECK(cudaMalloc((void**)&dB1, sizeof(int)));
    CHECK(cudaMalloc((void**)&dB2, sizeof(int)));
    CHECK(cudaMalloc((void**)&dB3, sizeof(int)));
    CHECK(cudaMalloc((void**)&dB4, sizeof(int)));

    // Step 5: Copy CPU data to GPU
    CHECK(cudaMemcpy(dA, hA, N * sizeof(int),
                     cudaMemcpyHostToDevice));

    // Initialize GPU counters to zero
    CHECK(cudaMemset(dB1, 0, sizeof(int)));
    CHECK(cudaMemset(dB2, 0, sizeof(int)));
    CHECK(cudaMemset(dB3, 0, sizeof(int)));
    CHECK(cudaMemset(dB4, 0, sizeof(int)));

    // Step 6: Launch GPU Kernel
    int threadsPerBlock = 64;
    int blocks = (N + threadsPerBlock - 1) / threadsPerBlock;

    computeHistogram<<<blocks, threadsPerBlock>>>(
        dA, dB1, dB2, dB3, dB4);

    CHECK(cudaGetLastError());
    CHECK(cudaDeviceSynchronize());

    // Step 7: Copy results GPU to CPU
    CHECK(cudaMemcpy(&hB1, dB1, sizeof(int),
                     cudaMemcpyDeviceToHost));
    CHECK(cudaMemcpy(&hB2, dB2, sizeof(int),
                     cudaMemcpyDeviceToHost));
    CHECK(cudaMemcpy(&hB3, dB3, sizeof(int),
                     cudaMemcpyDeviceToHost));
    CHECK(cudaMemcpy(&hB4, dB4, sizeof(int),
                     cudaMemcpyDeviceToHost));

    // Step 8: Display histogram
    cout << "\nHistogram Distribution\n";
    cout << "--------------------------\n";
    cout << "Bin 1 [10-31]: " << hB1 << endl;
    cout << "Bin 2 [32-54]: " << hB2 << endl;
    cout << "Bin 3 [55-76]: " << hB3 << endl;
    cout << "Bin 4 [77-99]: " << hB4 << endl;

    int total = hB1 + hB2 + hB3 + hB4;

    cout << "--------------------------\n";
    cout << "Total Readings: " << total << endl;

    if (total == N)
        cout << "Verification PASSED!" << endl;
    else
        cout << "Verification FAILED!" << endl;

    // Step 9: Free memory
    cudaFree(dA);
    cudaFree(dB1);
    cudaFree(dB2);
    cudaFree(dB3);
    cudaFree(dB4);

    delete[] hA;

    return (total == N) ? 0 : 1;
}
