
#include <iostream>
#include <cstdlib>
#include <ctime>
#include <cuda_runtime.h>
using namespace std;

#define N 60
#define K 3

// GPU Kernel
__global__ void thresholdAndScaleKernel(int *dA, int *dC) {
    int i = blockIdx.x * blockDim.x + threadIdx.x;

    if (i < N) {
        int scaled = dA[i] * K;

        if (scaled <= 31)
            dC[i] = 0;
        else if (scaled <= 54)
            dC[i] = 1;
        else if (scaled <= 76)
            dC[i] = 2;
        else
            dC[i] = 3;
    }
}

int main() {
    srand(time(0));

    // Step 1: Allocate CPU memory
    int *hA = new int[N];
    int *hC = new int[N];

    // Step 2: Generate random readings
    for (int i = 0; i < N; i++) {
        hA[i] = 10 + rand() % 90;
    }

    // Step 3: Allocate GPU memory
    int *dA, *dC;

    cudaError_t err;
    err = cudaMalloc((void**)&dA, N * sizeof(int));
    if (err != cudaSuccess) {
        cerr << cudaGetErrorString(err) << endl;
        delete[] hA;
        delete[] hC;
        return 1;
    }

    err = cudaMalloc((void**)&dC, N * sizeof(int));
    if (err != cudaSuccess) {
        cerr << cudaGetErrorString(err) << endl;
        cudaFree(dA);
        delete[] hA;
        delete[] hC;
        return 1;
    }

    // Step 4: Copy CPU data to GPU
    err = cudaMemcpy(dA, hA, N * sizeof(int),
                     cudaMemcpyHostToDevice);
    if (err != cudaSuccess) {
        cerr << cudaGetErrorString(err) << endl;
        cudaFree(dA);
        cudaFree(dC);
        delete[] hA;
        delete[] hC;
        return 1;
    }

    // Step 5: Launch GPU Kernel
    int threadsPerBlock = 64;
    int blocks = (N + threadsPerBlock - 1) / threadsPerBlock;

    thresholdAndScaleKernel<<<blocks, threadsPerBlock>>>(dA, dC);

    // Check GPU execution
    err = cudaGetLastError();
    if (err == cudaSuccess)
        err = cudaDeviceSynchronize();

    if (err != cudaSuccess) {
        cerr << cudaGetErrorString(err) << endl;
        cudaFree(dA);
        cudaFree(dC);
        delete[] hA;
        delete[] hC;
        return 1;
    }

    // Step 6: Copy results GPU to CPU
    err = cudaMemcpy(hC, dC, N * sizeof(int),
                     cudaMemcpyDeviceToHost);
    if (err != cudaSuccess) {
        cerr << cudaGetErrorString(err) << endl;
        cudaFree(dA);
        cudaFree(dC);
        delete[] hA;
        delete[] hC;
        return 1;
    }

    // Step 7: Display and verify results
    bool valid = true;

    cout << "Original\tScaled\tBin\n";

    for (int i = 0; i < N; i++) {
        int scaled = hA[i] * K;
        int expected;

        if (scaled <= 31) expected = 0;
        else if (scaled <= 54) expected = 1;
        else if (scaled <= 76) expected = 2;
        else expected = 3;

        if (hC[i] != expected)
            valid = false;

        cout << hA[i] << "\t\t"
             << scaled << "\t"
             << hC[i] << endl;
    }

    cout << (valid ? "Verification PASSED"
                   : "Verification FAILED") << endl;

    // Step 8: Free memory
    cudaFree(dA);
    cudaFree(dC);
    delete[] hA;
    delete[] hC;

    return valid ? 0 : 1;
}
