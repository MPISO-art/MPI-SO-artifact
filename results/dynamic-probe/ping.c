/* Two ranks, one live request per rank. Only the independent work and
 * the address of one nonoverlapping store change between the three cases. */
#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

#ifdef PROBE_SE
#define init(a,b) MPI_Init(a,b)
#define buffer(n) calloc((n)+8192, 1)
#define stamp() 0.0
#define finish(b) free(b)
#define warm 0
#else
void init(int *,char ***);
unsigned char *buffer(int);
double stamp(void);
void finish(unsigned char *);
#define warm 10
#endif

static unsigned work(unsigned state, int amount) {
    for (int j = 0; j < amount; ++j)
        state = (state ^ (state >> 13)) * 1664525u + 1013904223u;
    return state;
}

int main(int argc, char **argv) {
    init(&argc, &argv);
    int rank, size;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    MPI_Comm_size(MPI_COMM_WORLD, &size);
    if (argc != 5 || size != 2) return 2;
    int n = atoi(argv[1]), reps = atoi(argv[2]), amount = atoi(argv[3]), offset = atoi(argv[4]);
    if (n < 8 || n > 16777216 || reps < 1 || reps > 100000 ||
        amount < 0 || (offset != 0 && offset != 4096)) return 2;
    unsigned char *b = buffer(n);
    volatile unsigned char *pad = b + n + offset;
    unsigned state = 1, bad = 0;
    double start = 0;
    b[0] = 1;
    b[n-1] = 173;
    for (int i = 0; i < reps+warm; ++i) {
        if (i == warm) {
            MPI_Barrier(MPI_COMM_WORLD);
            start = stamp();
        }
        if (rank == 0) {
            MPI_Send(b, n, MPI_BYTE, 1, 1, MPI_COMM_WORLD);
            *pad = 3;
            state = work(state, amount);
            b[0] = 0;
            MPI_Recv(b, n, MPI_BYTE, 1, 2, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
            *pad = 4;
            state = work(state, amount);
            bad += b[0] != (unsigned char)(2*i+2);
            bad += b[n-1] != 173;
            b[0]++;
        } else {
            MPI_Recv(b, n, MPI_BYTE, 0, 1, MPI_COMM_WORLD, MPI_STATUS_IGNORE);
            *pad = 4;
            state = work(state, amount);
            bad += b[0] != (unsigned char)(2*i+1);
            bad += b[n-1] != 173;
            b[0]++;
            MPI_Send(b, n, MPI_BYTE, 0, 2, MPI_COMM_WORLD);
            *pad = 3;
            state = work(state, amount);
            b[0] = 0;
        }
    }
    MPI_Barrier(MPI_COMM_WORLD);
    double elapsed = stamp() - start;
    printf("rank=%d bad=%u state=%u seconds=%.9f\n", rank, bad, state, elapsed);
    finish(b);
    MPI_Finalize();
    return bad != 0;
}
