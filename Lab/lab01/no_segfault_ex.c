#include <stdio.h>
int main() {
    int a[5] = {1, 2, 3, 4, 5};
    unsigned total = 0;
#ifdef ERROR
    for (int j = 0; j < sizeof(a); j++) {
#else
    for (int j = 0; j < sizeof(a) / sizeof(a[0]); j++) {
#endif
        total += a[j];
    }
    // printf("sum of array is %d\n", total);
    printf("sum of array is %u\n", total);
}