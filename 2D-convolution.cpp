
#include <iostream>
using namespace std;

int main()
{
    const int H = 6, W = 6;
    const int KH = 3, KW = 3;

    int A[H][W] = {
        {5, 5, 10, 29, 36, 92},
        {25, 29, 32, 18, 2, 10},
        {16, 98, 18, 19, 28, 20},
        {13, 32, 108, 25, 32, 35},
        {14, 46, 26, 15, 1, 2},
        {16, 95, 38, 1, 0, 40}};

    int K[KH][KW] = {
        {5, 6, 7},
        {8, 9, 10},
        {11, 12, 13}};

    // APPROACH 1: WITHOUT PADDING
    cout << "WITHOUT PADDING:\n";

    int sum1 = 0;

    for (int i = 0; i <= H - KH; i++)
    {
        for (int j = 0; j <= W - KW; j++)
        {

            int weightedSum = 0;

            for (int x = 0; x < KH; x++)
            {
                for (int y = 0; y < KW; y++)
                {
                    weightedSum += A[i + x][j + y] * K[x][y];
                }
            }

            cout << weightedSum << " ";
            sum1 += weightedSum;
        }
        cout << endl;
    }

    cout << "Cumulative Sum = " << sum1 << endl;

    // APPROACH 2: WITH ZERO PADDING
    cout << "\nWITH PADDING:\n";

    // Padding: top=1, bottom=1, left=1, right=1
    int P[H + 2][W + 2] = {0};

    // Copy original matrix into padded matrix
    for (int i = 0; i < H; i++)
    {
        for (int j = 0; j < W; j++)
        {
            P[i][j + 1] = A[i][j];
        }
    }

    int sum2 = 0;

    for (int i = 0; i < H; i++)
    {
        for (int j = 0; j < W; j++)
        {

            int weightedSum = 0;

            for (int x = 0; x < KH; x++)
            {
                for (int y = 0; y < KW; y++)
                {
                    weightedSum += P[i + x][j + y] * K[x][y];
                }
            }

            cout << weightedSum << " ";
            sum2 += weightedSum;
        }
        cout << endl;
    }

    cout << "Cumulative Sum = " << sum2 << endl;

    return 0;
}
