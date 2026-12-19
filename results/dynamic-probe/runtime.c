/* Scoped mechanism probe, not CommMama. Linux, ordinary 4 KiB pages,
 * two ranks, one live contiguous MPI_BYTE request per rank. */
#define _GNU_SOURCE
#include <mpi.h>
#include <pthread.h>
#include <sched.h>
#include <signal.h>
#include <stdatomic.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <sys/mman.h>
#include <unistd.h>

static unsigned char *app, *wire;
static size_t bytes;
#ifdef AUDIT
static int started, waited;
int MPI_Isend(const void *p,int n,MPI_Datatype t,int dst,int tag_,MPI_Comm c,MPI_Request *r) {
    ++started;
    return PMPI_Isend(p,n,t,dst,tag_,c,r);
}
int MPI_Irecv(void *p,int n,MPI_Datatype t,int src,int tag_,MPI_Comm c,MPI_Request *r) {
    ++started;
    return PMPI_Irecv(p,n,t,src,tag_,c,r);
}
int MPI_Wait(MPI_Request *r,MPI_Status *s) {
    ++waited;
    return PMPI_Wait(r,s);
}
#endif
#ifdef DYNAMIC
extern int probe_core(int rank, int offset);
static int rank;
static unsigned completed;
static pthread_t worker, owner;
static struct sigaction old;
static int peer, tag, len;
static _Atomic int job;  /* 0 idle, 1 send, 2 receive, -1 stop */
static _Atomic uintptr_t lo, hi, true_end;
static _Atomic int faults, padding_faults;
_Static_assert(ATOMIC_INT_LOCK_FREE == 2 && ATOMIC_LONG_LOCK_FREE == 2, "lock-free atomics needed");

static void drain(void) {
    while (atomic_load_explicit(&job, memory_order_acquire) > 0)
        __asm__ volatile("pause" ::: "memory");
}

/* No MPI, allocation, stdio or locks in the fault handler. Only resume
 * for permission faults on our mapped application view. */
static void on_access(int sig, siginfo_t *si, void *context) {
    (void)context;
    uintptr_t addr = (uintptr_t)si->si_addr;
    if (sig != SIGSEGV || si->si_code != SEGV_ACCERR || addr < lo || addr >= hi)
        _exit(125);
    ++faults;
    if (addr >= true_end) ++padding_faults;
    drain();
}

static void *progress(void *arg) {
    (void)arg;
    cpu_set_t mask;
    CPU_ZERO(&mask);
    int cpu = probe_core(rank, 2);
    CPU_SET(cpu, &mask);
    if (sched_setaffinity(0, sizeof mask, &mask) ||
        sched_getaffinity(0, sizeof mask, &mask) ||
        CPU_COUNT(&mask) != 1 || !CPU_ISSET(cpu, &mask)) abort();
    printf("worker_rank=%d cpu=%d\n", rank, cpu);
    for (;;) {
        int j = atomic_load_explicit(&job, memory_order_acquire);
        if (!j) { __asm__ volatile("pause"); continue; }
        if (j < 0) return NULL;
        MPI_Request req;
        if (j == 1) PMPI_Isend(wire,len,MPI_BYTE,peer,tag,MPI_COMM_WORLD,&req);
        else PMPI_Irecv(wire,len,MPI_BYTE,peer,tag,MPI_COMM_WORLD,&req);
        int done = 0;
        while (!done) PMPI_Test(&req, &done, MPI_STATUS_IGNORE);
        if (req != MPI_REQUEST_NULL) abort();
        ++completed;
        if (mprotect(app, len, PROT_READ | PROT_WRITE)) abort();
        atomic_store_explicit(&job, 0, memory_order_release);
    }
}

static int submit(int op, const void *p, int n, MPI_Datatype type, int other, int t, MPI_Comm c) {
    if (!pthread_equal(pthread_self(), owner) || p != app || type != MPI_BYTE ||
        c != MPI_COMM_WORLD || n <= 0 || n != (int)bytes-8192) abort();
    drain();
    peer = other;
    tag = t;
    len = n;
    if (mprotect(app, len, op == 1 ? PROT_READ : PROT_NONE)) abort();
    atomic_store_explicit(&job, op, memory_order_release);
    return MPI_SUCCESS;
}

int MPI_Send(const void *p,int n,MPI_Datatype t,int dst,int tag_,MPI_Comm c) {
    return submit(1,p,n,t,dst,tag_,c);
}
int MPI_Recv(void *p,int n,MPI_Datatype t,int src,int tag_,MPI_Comm c,MPI_Status *s) {
    if (s != MPI_STATUS_IGNORE) abort();
    return submit(2,p,n,t,src,tag_,c);
}
int MPI_Barrier(MPI_Comm comm) {
    drain();
    return PMPI_Barrier(comm);
}
#endif

void init(int *argc, char ***argv) {
    int provided;
    MPI_Init_thread(argc,argv,MPI_THREAD_SERIALIZED,&provided);
    if (provided < MPI_THREAD_SERIALIZED || sysconf(_SC_PAGESIZE) != 4096) abort();
}

unsigned char *buffer(int n) {
    int fd = memfd_create("ping",MFD_CLOEXEC);
    bytes = n+8192;
    if (fd < 0 || ftruncate(fd,bytes)) abort();
    app = mmap(NULL,bytes,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);
    wire = mmap(NULL,bytes,PROT_READ|PROT_WRITE,MAP_SHARED,fd,0);
    if (app == MAP_FAILED || wire == MAP_FAILED) abort();
    close(fd);
    for (size_t i=0; i<bytes; i+=4096) app[i] = wire[i] = 0;
#ifdef DYNAMIC
    PMPI_Comm_rank(MPI_COMM_WORLD, &rank);
    lo = (uintptr_t)app;
    true_end = lo+n;
    hi = lo+((n+4095)/4096)*4096;
    owner = pthread_self();
    struct sigaction sa = {.sa_flags=SA_SIGINFO, .sa_sigaction=on_access};
    sigemptyset(&sa.sa_mask);
    if (sigaction(SIGSEGV,&sa,&old) || pthread_create(&worker,NULL,progress,NULL)) abort();
#endif
    return app;
}

double stamp(void) {
#ifdef DYNAMIC
    drain();
    static int started;
    if (!started++) faults = padding_faults = 0;
#endif
    return MPI_Wtime();
}

void finish(unsigned char *p) {
    if (app != p) abort();
#ifdef AUDIT
    printf("issued=%d waited=%d\n",started,waited);
#endif
#ifdef DYNAMIC
    drain();
    job = -1;
    if (pthread_join(worker,NULL) || sigaction(SIGSEGV,&old,NULL)) abort();
    printf("faults=%d padding_faults=%d completed=%u\n",faults,padding_faults,completed);
#endif
    munmap(wire,bytes);
    munmap(app,bytes);
}
