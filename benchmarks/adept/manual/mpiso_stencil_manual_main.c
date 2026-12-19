#include <mpi.h>
#include <stdlib.h>

#include "level1.h"

#ifndef ADEPT_STENCIL_POINTS
#define ADEPT_STENCIL_POINTS 5
#endif

#ifndef ADEPT_STENCIL_SIZE
#define ADEPT_STENCIL_SIZE 8
#endif

extern unsigned int adept_stencil_reps;

int main(int argc, char **argv) {
    unsigned int size = ADEPT_STENCIL_SIZE;
    if (argc > 1) {
        unsigned long value = strtoul(argv[1], NULL, 10);
        if (value >= 4)
            size = (unsigned int)value;
    }
    if (argc > 2) {
        unsigned long value = strtoul(argv[2], NULL, 10);
        if (value > 0)
            adept_stencil_reps = (unsigned int)value;
    }

    MPI_Init(&argc, &argv);
#if ADEPT_STENCIL_POINTS == 5
    double_stencil5_overlapped(size);
#elif ADEPT_STENCIL_POINTS == 9
    double_stencil9_overlapped(size);
#elif ADEPT_STENCIL_POINTS == 19
    double_stencil19_overlapped(size);
#elif ADEPT_STENCIL_POINTS == 27
    double_stencil27_overlapped(size);
#else
#error "Unsupported ADEPT_STENCIL_POINTS"
#endif
    MPI_Finalize();
    return 0;
}
