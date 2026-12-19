/* Normalized PRACE CodeVault heat-equation benchmark for MPISO.
 *
 * The original C version uses MPI derived datatypes and image/checkpoint I/O.
 * This version keeps the heat-stencil computation and the four-neighbor halo
 * exchange, but makes halo buffers explicit contiguous double arrays.
 *
 * Build modes:
 *   default: manual nonblocking reference, Isend/Irecv + interior + Waitall
 *   PRACE_HEAT_BLOCKING=1: blocking baseline, Send/Recv + interior
 */

#include <math.h>
#include <mpi.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

#ifndef PRACE_HEAT_BLOCKING
#define PRACE_HEAT_BLOCKING 0
#endif

#define DX 0.01
#define DY 0.01
#define DEFAULT_ROWS 32
#define DEFAULT_COLS 32
#define DEFAULT_STEPS 2

typedef struct {
    int nx;
    int ny;
    int nx_full;
    int ny_full;
    double dx;
    double dy;
    double *data;
} field;

typedef struct {
    int size;
    int rank;
    int dims[2];
    int coords[2];
    int nup;
    int ndown;
    int nleft;
    int nright;
    int row_count;
    int col_count;
    int request_count;
    MPI_Comm comm;
    MPI_Request requests[8];
    double *send_left;
    double *send_right;
    double *recv_left;
    double *recv_right;
} parallel_data;

static int idx(int i, int j, int width)
{
    return i * width + j;
}

static double *malloc_2d(int nx, int ny)
{
    double *array = (double *)malloc((size_t)nx * (size_t)ny * sizeof(double));
    if (!array) {
        fprintf(stderr, "allocation failed for %d x %d field\n", nx, ny);
        MPI_Abort(MPI_COMM_WORLD, 1);
    }
    return array;
}

static double *malloc_buffer(int count)
{
    double *array = (double *)malloc((size_t)count * sizeof(double));
    if (!array) {
        fprintf(stderr, "allocation failed for halo buffer of %d doubles\n", count);
        MPI_Abort(MPI_COMM_WORLD, 1);
    }
    return array;
}

static void free_2d(double *array)
{
    free(array);
}

static void copy_field(field *src, field *dst)
{
    memcpy(dst->data, src->data,
           (size_t)(src->nx + 2) * (size_t)(src->ny + 2) * sizeof(double));
}

static void swap_fields(field *a, field *b)
{
    double *tmp = a->data;
    a->data = b->data;
    b->data = tmp;
}

static void allocate_field(field *temperature)
{
    temperature->data = malloc_2d(temperature->nx + 2, temperature->ny + 2);
    memset(temperature->data, 0, (size_t)(temperature->nx + 2) *
                                  (size_t)(temperature->ny + 2) * sizeof(double));
}

static void parallel_setup(parallel_data *parallel, int rows, int cols)
{
    int periods[2] = {0, 0};
    int dims[2] = {0, 0};
    int world_size = 0;

    MPI_Comm_size(MPI_COMM_WORLD, &world_size);
    MPI_Dims_create(world_size, 2, dims);

    if ((rows / dims[0]) * dims[0] != rows) {
        fprintf(stderr, "rows=%d is not divisible by process-grid x=%d\n",
                rows, dims[0]);
        MPI_Abort(MPI_COMM_WORLD, 2);
    }
    if ((cols / dims[1]) * dims[1] != cols) {
        fprintf(stderr, "cols=%d is not divisible by process-grid y=%d\n",
                cols, dims[1]);
        MPI_Abort(MPI_COMM_WORLD, 2);
    }

    MPI_Cart_create(MPI_COMM_WORLD, 2, dims, periods, 0, &parallel->comm);
    MPI_Comm_size(parallel->comm, &parallel->size);
    MPI_Comm_rank(parallel->comm, &parallel->rank);
    MPI_Cart_coords(parallel->comm, parallel->rank, 2, parallel->coords);
    MPI_Cart_shift(parallel->comm, 0, 1, &parallel->nup, &parallel->ndown);
    MPI_Cart_shift(parallel->comm, 1, 1, &parallel->nleft, &parallel->nright);

    parallel->dims[0] = dims[0];
    parallel->dims[1] = dims[1];
    parallel->row_count = cols / dims[1] + 2;
    parallel->col_count = rows / dims[0] + 2;
    parallel->request_count = 0;
    parallel->send_left = malloc_buffer(parallel->col_count);
    parallel->send_right = malloc_buffer(parallel->col_count);
    parallel->recv_left = malloc_buffer(parallel->col_count);
    parallel->recv_right = malloc_buffer(parallel->col_count);

    if (parallel->rank == 0) {
        printf("PRACE heat decomposition %d x %d\n", dims[0], dims[1]);
        printf("PRACE heat local domain %d x %d\n",
               rows / dims[0], cols / dims[1]);
    }
}

static void set_field_dimensions(field *temperature, int rows, int cols,
                                 parallel_data *parallel)
{
    temperature->dx = DX;
    temperature->dy = DY;
    temperature->nx = rows / parallel->dims[0];
    temperature->ny = cols / parallel->dims[1];
    temperature->nx_full = rows;
    temperature->ny_full = cols;
}

static void generate_field(field *temperature, parallel_data *parallel)
{
    int i, j;
    int width = temperature->ny + 2;
    double radius = temperature->nx_full / 6.0;

    allocate_field(temperature);

    for (i = 0; i < temperature->nx + 2; i++) {
        for (j = 0; j < temperature->ny + 2; j++) {
            int global_i = i + parallel->coords[0] * temperature->nx -
                           temperature->nx_full / 2 + 1;
            int global_j = j + parallel->coords[1] * temperature->ny -
                           temperature->ny_full / 2 + 1;
            int offset = idx(i, j, width);
            if ((double)(global_i * global_i + global_j * global_j) <
                radius * radius) {
                temperature->data[offset] = 5.0;
            } else {
                temperature->data[offset] = 65.0;
            }
        }
    }

    if (parallel->coords[1] == 0) {
        for (i = 0; i < temperature->nx + 2; i++) {
            temperature->data[idx(i, 0, width)] = 20.0;
        }
    }
    if (parallel->coords[1] == parallel->dims[1] - 1) {
        for (i = 0; i < temperature->nx + 2; i++) {
            temperature->data[idx(i, temperature->ny + 1, width)] = 70.0;
        }
    }
    if (parallel->coords[0] == 0) {
        for (j = 0; j < temperature->ny + 2; j++) {
            temperature->data[idx(0, j, width)] = 85.0;
        }
    }
    if (parallel->coords[0] == parallel->dims[0] - 1) {
        for (j = 0; j < temperature->ny + 2; j++) {
            temperature->data[idx(temperature->nx + 1, j, width)] = 5.0;
        }
    }
}

static void initialize(int argc, char **argv, field *current, field *previous,
                       int *nsteps, parallel_data *parallel)
{
    int rows = DEFAULT_ROWS;
    int cols = DEFAULT_COLS;
    *nsteps = DEFAULT_STEPS;

    if (argc == 2) {
        *nsteps = atoi(argv[1]);
    } else if (argc == 4) {
        rows = atoi(argv[1]);
        cols = atoi(argv[2]);
        *nsteps = atoi(argv[3]);
    } else if (argc != 1) {
        if (parallel->rank == 0) {
            printf("Usage: %s [steps] or %s rows cols steps\n",
                   argv[0], argv[0]);
        }
        MPI_Abort(MPI_COMM_WORLD, 3);
    }

    if (rows < 8 || cols < 8 || *nsteps < 1) {
        fprintf(stderr, "rows/cols must be >= 8 and steps must be >= 1\n");
        MPI_Abort(MPI_COMM_WORLD, 4);
    }

    parallel_setup(parallel, rows, cols);
    set_field_dimensions(current, rows, cols, parallel);
    set_field_dimensions(previous, rows, cols, parallel);
    generate_field(current, parallel);
    allocate_field(previous);
    copy_field(current, previous);
}

static void pack_column(field *temperature, int column, double *buffer)
{
    int i;
    int width = temperature->ny + 2;
    for (i = 0; i < temperature->nx + 2; i++) {
        buffer[i] = temperature->data[idx(i, column, width)];
    }
}

static void unpack_column(field *temperature, int column, double *buffer)
{
    int i;
    int width = temperature->ny + 2;
    for (i = 0; i < temperature->nx + 2; i++) {
        temperature->data[idx(i, column, width)] = buffer[i];
    }
}

static void post_isend(parallel_data *parallel, double *buffer, int count,
                       int peer, int tag)
{
    if (peer == MPI_PROC_NULL) {
        return;
    }
    MPI_Isend(buffer, count, MPI_DOUBLE, peer, tag, parallel->comm,
              &parallel->requests[parallel->request_count++]);
}

static void post_irecv(parallel_data *parallel, double *buffer, int count,
                       int peer, int tag)
{
    if (peer == MPI_PROC_NULL) {
        return;
    }
    MPI_Irecv(buffer, count, MPI_DOUBLE, peer, tag, parallel->comm,
              &parallel->requests[parallel->request_count++]);
}

static void exchange_init(field *temperature, parallel_data *parallel)
{
    int width = temperature->ny + 2;

    pack_column(temperature, 1, parallel->send_left);
    pack_column(temperature, temperature->ny, parallel->send_right);

#if PRACE_HEAT_BLOCKING
    if (parallel->nup != MPI_PROC_NULL) {
        if (parallel->rank < parallel->nup) {
            MPI_Send(&temperature->data[idx(1, 0, width)], parallel->row_count,
                     MPI_DOUBLE, parallel->nup, 11, parallel->comm);
            MPI_Recv(&temperature->data[idx(0, 0, width)], parallel->row_count,
                     MPI_DOUBLE, parallel->nup, 12, parallel->comm,
                     MPI_STATUS_IGNORE);
        } else {
            MPI_Recv(&temperature->data[idx(0, 0, width)], parallel->row_count,
                     MPI_DOUBLE, parallel->nup, 12, parallel->comm,
                     MPI_STATUS_IGNORE);
            MPI_Send(&temperature->data[idx(1, 0, width)], parallel->row_count,
                     MPI_DOUBLE, parallel->nup, 11, parallel->comm);
        }
    }

    if (parallel->ndown != MPI_PROC_NULL) {
        if (parallel->rank < parallel->ndown) {
            MPI_Send(&temperature->data[idx(temperature->nx, 0, width)],
                     parallel->row_count, MPI_DOUBLE, parallel->ndown, 12,
                     parallel->comm);
            MPI_Recv(&temperature->data[idx(temperature->nx + 1, 0, width)],
                     parallel->row_count, MPI_DOUBLE, parallel->ndown, 11,
                     parallel->comm, MPI_STATUS_IGNORE);
        } else {
            MPI_Recv(&temperature->data[idx(temperature->nx + 1, 0, width)],
                     parallel->row_count, MPI_DOUBLE, parallel->ndown, 11,
                     parallel->comm, MPI_STATUS_IGNORE);
            MPI_Send(&temperature->data[idx(temperature->nx, 0, width)],
                     parallel->row_count, MPI_DOUBLE, parallel->ndown, 12,
                     parallel->comm);
        }
    }

    if (parallel->nleft != MPI_PROC_NULL) {
        if (parallel->rank < parallel->nleft) {
            MPI_Send(parallel->send_left, parallel->col_count, MPI_DOUBLE,
                     parallel->nleft, 13, parallel->comm);
            MPI_Recv(parallel->recv_left, parallel->col_count, MPI_DOUBLE,
                     parallel->nleft, 14, parallel->comm, MPI_STATUS_IGNORE);
        } else {
            MPI_Recv(parallel->recv_left, parallel->col_count, MPI_DOUBLE,
                     parallel->nleft, 14, parallel->comm, MPI_STATUS_IGNORE);
            MPI_Send(parallel->send_left, parallel->col_count, MPI_DOUBLE,
                     parallel->nleft, 13, parallel->comm);
        }
    }

    if (parallel->nright != MPI_PROC_NULL) {
        if (parallel->rank < parallel->nright) {
            MPI_Send(parallel->send_right, parallel->col_count, MPI_DOUBLE,
                     parallel->nright, 14, parallel->comm);
            MPI_Recv(parallel->recv_right, parallel->col_count, MPI_DOUBLE,
                     parallel->nright, 13, parallel->comm, MPI_STATUS_IGNORE);
        } else {
            MPI_Recv(parallel->recv_right, parallel->col_count, MPI_DOUBLE,
                     parallel->nright, 13, parallel->comm, MPI_STATUS_IGNORE);
            MPI_Send(parallel->send_right, parallel->col_count, MPI_DOUBLE,
                     parallel->nright, 14, parallel->comm);
        }
    }
#else
    parallel->request_count = 0;
    post_isend(parallel, &temperature->data[idx(1, 0, width)],
               parallel->row_count, parallel->nup, 11);
    post_irecv(parallel, &temperature->data[idx(0, 0, width)],
               parallel->row_count, parallel->nup, 12);
    post_isend(parallel, &temperature->data[idx(temperature->nx, 0, width)],
               parallel->row_count, parallel->ndown, 12);
    post_irecv(parallel, &temperature->data[idx(temperature->nx + 1, 0, width)],
               parallel->row_count, parallel->ndown, 11);
    post_isend(parallel, parallel->send_left, parallel->col_count,
               parallel->nleft, 13);
    post_irecv(parallel, parallel->recv_left, parallel->col_count,
               parallel->nleft, 14);
    post_isend(parallel, parallel->send_right, parallel->col_count,
               parallel->nright, 14);
    post_irecv(parallel, parallel->recv_right, parallel->col_count,
               parallel->nright, 13);
#endif
}

static void exchange_finalize(field *temperature, parallel_data *parallel)
{
#if !PRACE_HEAT_BLOCKING
    if (parallel->request_count > 0) {
        MPI_Waitall(parallel->request_count, parallel->requests,
                    MPI_STATUSES_IGNORE);
    }
#endif
    if (parallel->nleft != MPI_PROC_NULL) {
        unpack_column(temperature, 0, parallel->recv_left);
    }
    if (parallel->nright != MPI_PROC_NULL) {
        unpack_column(temperature, temperature->ny + 1, parallel->recv_right);
    }
}

static void evolve_interior(field *curr, field *prev, double a, double dt)
{
    int i, j;
    int width = curr->ny + 2;
    double dx2 = prev->dx * prev->dx;
    double dy2 = prev->dy * prev->dy;

    for (i = 2; i < curr->nx; i++) {
        for (j = 2; j < curr->ny; j++) {
            int ic = idx(i, j, width);
            int iu = idx(i + 1, j, width);
            int id = idx(i - 1, j, width);
            int ir = idx(i, j + 1, width);
            int il = idx(i, j - 1, width);
            curr->data[ic] = prev->data[ic] + a * dt *
                ((prev->data[iu] - 2.0 * prev->data[ic] + prev->data[id]) / dx2 +
                 (prev->data[ir] - 2.0 * prev->data[ic] + prev->data[il]) / dy2);
        }
    }
}

static void evolve_edges(field *curr, field *prev, double a, double dt)
{
    int i, j;
    int width = curr->ny + 2;
    double dx2 = prev->dx * prev->dx;
    double dy2 = prev->dy * prev->dy;

    i = 1;
    for (j = 1; j < curr->ny + 1; j++) {
        int ic = idx(i, j, width);
        int iu = idx(i + 1, j, width);
        int id = idx(i - 1, j, width);
        int ir = idx(i, j + 1, width);
        int il = idx(i, j - 1, width);
        curr->data[ic] = prev->data[ic] + a * dt *
            ((prev->data[iu] - 2.0 * prev->data[ic] + prev->data[id]) / dx2 +
             (prev->data[ir] - 2.0 * prev->data[ic] + prev->data[il]) / dy2);
    }

    i = curr->nx;
    for (j = 1; j < curr->ny + 1; j++) {
        int ic = idx(i, j, width);
        int iu = idx(i + 1, j, width);
        int id = idx(i - 1, j, width);
        int ir = idx(i, j + 1, width);
        int il = idx(i, j - 1, width);
        curr->data[ic] = prev->data[ic] + a * dt *
            ((prev->data[iu] - 2.0 * prev->data[ic] + prev->data[id]) / dx2 +
             (prev->data[ir] - 2.0 * prev->data[ic] + prev->data[il]) / dy2);
    }

    j = 1;
    for (i = 1; i < curr->nx + 1; i++) {
        int ic = idx(i, j, width);
        int iu = idx(i + 1, j, width);
        int id = idx(i - 1, j, width);
        int ir = idx(i, j + 1, width);
        int il = idx(i, j - 1, width);
        curr->data[ic] = prev->data[ic] + a * dt *
            ((prev->data[iu] - 2.0 * prev->data[ic] + prev->data[id]) / dx2 +
             (prev->data[ir] - 2.0 * prev->data[ic] + prev->data[il]) / dy2);
    }

    j = curr->ny;
    for (i = 1; i < curr->nx + 1; i++) {
        int ic = idx(i, j, width);
        int iu = idx(i + 1, j, width);
        int id = idx(i - 1, j, width);
        int ir = idx(i, j + 1, width);
        int il = idx(i, j - 1, width);
        curr->data[ic] = prev->data[ic] + a * dt *
            ((prev->data[iu] - 2.0 * prev->data[ic] + prev->data[id]) / dx2 +
             (prev->data[ir] - 2.0 * prev->data[ic] + prev->data[il]) / dy2);
    }
}

static double local_reference(field *temperature)
{
    int width = temperature->ny + 2;
    int i = temperature->nx >= 5 ? 5 : temperature->nx;
    int j = temperature->ny >= 5 ? 5 : temperature->ny;
    return temperature->data[idx(i, j, width)];
}

static void finalize_fields(field *current, field *previous,
                            parallel_data *parallel)
{
    free_2d(current->data);
    free_2d(previous->data);
    free(parallel->send_left);
    free(parallel->send_right);
    free(parallel->recv_left);
    free(parallel->recv_right);
}

int main(int argc, char **argv)
{
    double a = 0.5;
    double dx2, dy2, dt;
    field current;
    field previous;
    parallel_data parallel;
    int nsteps = 0;
    int iter;

    memset(&parallel, 0, sizeof(parallel));
    MPI_Init(&argc, &argv);

    initialize(argc, argv, &current, &previous, &nsteps, &parallel);

    dx2 = current.dx * current.dx;
    dy2 = current.dy * current.dy;
    dt = dx2 * dy2 / (2.0 * a * (dx2 + dy2));

    for (iter = 0; iter < nsteps; iter++) {
        exchange_init(&previous, &parallel);
        evolve_interior(&current, &previous, a, dt);
        exchange_finalize(&previous, &parallel);
        evolve_edges(&current, &previous, a, dt);
        swap_fields(&current, &previous);
    }

    if (parallel.rank == 0) {
        printf("PRACE heat config %d %d %d ranks %d\n",
               previous.nx_full, previous.ny_full, nsteps, parallel.size);
        printf("PRACE heat reference %.12f\n", local_reference(&previous));
    }

    finalize_fields(&current, &previous, &parallel);
    MPI_Finalize();
    return 0;
}
