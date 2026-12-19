#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>

int main(int argc, char **argv) {
    MPI_Init(&argc, &argv);
    int rank;
    MPI_Comm_rank(MPI_COMM_WORLD, &rank);
    const int bytes = 4000000;
    char *data = calloc(3, bytes);
    MPI_Request req[3];
    for (int n = 1; n <= 3; ++n) {
        MPI_Barrier(MPI_COMM_WORLD);
        double start = MPI_Wtime();
        for (int i = 0; i < n; ++i) {
            if (i)
                smpi_execute_flops(1000000.0);
            char *p = data + i * bytes;
            if (rank == 0) {
                p[0] = i+1;
                MPI_Isend(p, bytes, MPI_CHAR, 1, 100-i, MPI_COMM_WORLD, &req[i]);
            } else {
                p[0] = 0;
                MPI_Irecv(p, bytes, MPI_CHAR, 0, 100-i, MPI_COMM_WORLD, &req[i]);
            }
        }
        if (rank == 0)
            MPI_Waitall(n, req, MPI_STATUSES_IGNORE);
        else for (int i = 0; i < n; ++i) {
            int idx;
            MPI_Waitany(n, req, &idx, MPI_STATUS_IGNORE);
            if (data[idx*bytes] != idx+1)
                MPI_Abort(MPI_COMM_WORLD, 2);
            printf("probe %d %d %.9f\n", n, idx, MPI_Wtime() - start);
        }
    }
    free(data);
    MPI_Finalize();
    return 0;
}
