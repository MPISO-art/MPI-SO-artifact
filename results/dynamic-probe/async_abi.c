/* Ping-Pong only. Translate the two predefined Open MPI handles and the
 * opaque request slots in the archived objects, not the generated schedule. */
#define _GNU_SOURCE
#include <mpi.h>
#include <dirent.h>
#include <sched.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

char ompi_mpi_comm_world, ompi_mpi_byte;
_Static_assert(sizeof(MPI_Request) <= sizeof(void *), "request slot too small");

static MPI_Comm world(void *comm) {
    if (comm != &ompi_mpi_comm_world) abort();
    return MPI_COMM_WORLD;
}

static MPI_Datatype byte(void *type) {
    if (type != &ompi_mpi_byte) abort();
    return MPI_BYTE;
}

int probe_core(int rank, int offset) {
    int cores[6];
    const char *setting = getenv("PROBE_CORES");
    if (!setting || sscanf(setting, "%d,%d,%d,%d,%d,%d", &cores[0], &cores[1],
                           &cores[2], &cores[3], &cores[4], &cores[5]) != 6) abort();
    return cores[3*rank + offset];
}

/* Identical thread support for both settings; inspect affinity before warmup. */
int __wrap_MPI_Init_thread(int *argc, char ***argv, int required, int *provided) {
    (void)required;
    int rc = PMPI_Init_thread(argc, argv, MPI_THREAD_MULTIPLE, provided);
    if (rc != MPI_SUCCESS || *provided != MPI_THREAD_MULTIPLE) abort();
    int rank;
    PMPI_Comm_rank(MPI_COMM_WORLD, &rank);
    DIR *tasks = opendir("/proc/self/task");
    if (!tasks) abort();
    int threads = 0, helper = 0, app = 0;
    struct dirent *e;
    while ((e = readdir(tasks))) {
        pid_t tid = atoi(e->d_name);
        if (tid <= 0) continue;
        cpu_set_t cores;
        CPU_ZERO(&cores);
        if (sched_getaffinity(tid, sizeof cores, &cores)) abort();
        ++threads;
        if (tid == getpid() && CPU_COUNT(&cores) == 1 && CPU_ISSET(probe_core(rank,0), &cores))
            app++;
        if (tid != getpid() && CPU_COUNT(&cores) == 1 && CPU_ISSET(probe_core(rank,1), &cores))
            helper++;
    }
    closedir(tasks);
    printf("placement rank=%d main=%d helper=%d threads=%d level=%d\n",
           rank, app, helper, threads, *provided);
    return rc;
}

int probe_MPI_Comm_rank(void *c, int *rank) { return MPI_Comm_rank(world(c), rank); }
int probe_MPI_Comm_size(void *c, int *size) { return MPI_Comm_size(world(c), size); }
int probe_MPI_Barrier(void *c) { return MPI_Barrier(world(c)); }

int probe_MPI_Send(const void *p, int n, void *t, int dest, int tag, void *c) {
    return MPI_Send(p, n, byte(t), dest, tag, world(c));
}

int probe_MPI_Recv(void *p, int n, void *t, int src, int tag, void *c, void *s) {
    if (s) abort();
    return MPI_Recv(p, n, byte(t), src, tag, world(c), MPI_STATUS_IGNORE);
}

int probe_MPI_Isend(const void *p, int n, void *t, int dest, int tag, void *c, void *slot) {
    MPI_Request req;
    int rc = MPI_Isend(p, n, byte(t), dest, tag, world(c), &req);
    if (rc != MPI_SUCCESS) abort();
    memcpy(slot, &req, sizeof req);
    return rc;
}

int probe_MPI_Irecv(void *p, int n, void *t, int src, int tag, void *c, void *slot) {
    MPI_Request req;
    int rc = MPI_Irecv(p, n, byte(t), src, tag, world(c), &req);
    if (rc != MPI_SUCCESS) abort();
    memcpy(slot, &req, sizeof req);
    return rc;
}

int probe_MPI_Wait(void *slot, void *unused_status) {
    /* The generated status is never read by this benchmark. */
    (void)unused_status;
    MPI_Request req;
    MPI_Status status;
    memcpy(&req, slot, sizeof req);
    int rc = MPI_Wait(&req, &status);
    if (rc != MPI_SUCCESS || req != MPI_REQUEST_NULL) abort();
    memcpy(slot, &req, sizeof req);
    return rc;
}
