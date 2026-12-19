; ModuleID = '<stdin>'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.ompi_predefined_communicator_t = type opaque
%struct.ompi_predefined_datatype_t = type opaque
%struct.ompi_request_t = type opaque
%struct.ompi_status_public_t = type { i32, i32, i32, i32, i64 }
%struct.ompi_communicator_t = type opaque
%struct.ompi_datatype_t = type opaque

@ompi_mpi_comm_world = external global %struct.ompi_predefined_communicator_t, align 1
@ompi_mpi_byte = external global %struct.ompi_predefined_datatype_t, align 1
@.str = private unnamed_addr constant [38 x i8] c"rank=%d bad=%u state=%u seconds=%.9f\0A\00", align 1
@enableSymbolicExecutionOptimization = global i1 true
@globalRequest = common global [6 x %struct.ompi_request_t*] zeroinitializer, align 16
@globalStatus = common global [6 x %struct.ompi_status_public_t] zeroinitializer, align 16
@globalFlags = common global [6 x i1] zeroinitializer, align 4
@globalTimeFlags = common global [6 x i1] zeroinitializer, align 4
@mpisoPathConstraints = common global [6 x i1] zeroinitializer, align 4
@mpisoSaOpt = global i1 true, align 1
@globalTimes = common global [6 x double] zeroinitializer, align 16
@mpisoWindowProfileSums = common global [6 x double] zeroinitializer, align 16
@mpisoWindowProfileCounts = common global [6 x i64] zeroinitializer, align 16
@mpisoComputeProfileStarts = common global [6 x double] zeroinitializer, align 16
@mpisoComputeProfilePendingSums = common global [6 x double] zeroinitializer, align 16
@mpisoComputeProfileSums = common global [6 x double] zeroinitializer, align 16
@mpisoComputeProfileCounts = common global [6 x i64] zeroinitializer, align 16
@mpisoCommProfileSums = common global [6 x double] zeroinitializer, align 16
@mpisoCommProfileCounts = common global [6 x i64] zeroinitializer, align 16

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, i8** noundef %1) #0 {
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  store i1 true, i1* @mpisoSaOpt, align 1
  store i1 true, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i8**, align 8
  %6 = alloca i32, align 4
  %7 = alloca i32, align 4
  %8 = alloca i32, align 4
  %9 = alloca i32, align 4
  %10 = alloca i32, align 4
  %11 = alloca i32, align 4
  %12 = alloca i8*, align 8
  %13 = alloca i8*, align 8
  %14 = alloca i32, align 4
  %15 = alloca i32, align 4
  %16 = alloca double, align 8
  %17 = alloca i32, align 4
  %18 = alloca double, align 8
  store i32 0, i32* %3, align 4
  store i32 %0, i32* %4, align 4
  store i8** %1, i8*** %5, align 8
  call void @init(i32* noundef %4, i8*** noundef %5) #4
  %19 = call i32 @MPI_Comm_rank(%struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), i32* noundef %6) #4
  %20 = call i32 @MPI_Comm_size(%struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), i32* noundef %7) #4
  %21 = load i32, i32* %4, align 4
  %22 = icmp ne i32 %21, 5
  br i1 %22, label %26, label %23

23:                                               ; preds = %2
  %24 = load i32, i32* %7, align 4
  %25 = icmp ne i32 %24, 2
  br i1 %25, label %26, label %27

26:                                               ; preds = %23, %2
  store i32 2, i32* %3, align 4
  br label %213

27:                                               ; preds = %23
  %28 = load i8**, i8*** %5, align 8
  %29 = getelementptr inbounds i8*, i8** %28, i64 1
  %30 = load i8*, i8** %29, align 8
  %31 = call i32 @atoi(i8* noundef %30) #5
  store i32 %31, i32* %8, align 4
  %32 = load i8**, i8*** %5, align 8
  %33 = getelementptr inbounds i8*, i8** %32, i64 2
  %34 = load i8*, i8** %33, align 8
  %35 = call i32 @atoi(i8* noundef %34) #5
  store i32 %35, i32* %9, align 4
  %36 = load i8**, i8*** %5, align 8
  %37 = getelementptr inbounds i8*, i8** %36, i64 3
  %38 = load i8*, i8** %37, align 8
  %39 = call i32 @atoi(i8* noundef %38) #5
  store i32 %39, i32* %10, align 4
  %40 = load i8**, i8*** %5, align 8
  %41 = getelementptr inbounds i8*, i8** %40, i64 4
  %42 = load i8*, i8** %41, align 8
  %43 = call i32 @atoi(i8* noundef %42) #5
  store i32 %43, i32* %11, align 4
  %44 = load i32, i32* %8, align 4
  %45 = icmp slt i32 %44, 8
  br i1 %45, label %64, label %46

46:                                               ; preds = %27
  %47 = load i32, i32* %8, align 4
  %48 = icmp sgt i32 %47, 16777216
  br i1 %48, label %64, label %49

49:                                               ; preds = %46
  %50 = load i32, i32* %9, align 4
  %51 = icmp slt i32 %50, 1
  br i1 %51, label %64, label %52

52:                                               ; preds = %49
  %53 = load i32, i32* %9, align 4
  %54 = icmp sgt i32 %53, 100000
  br i1 %54, label %64, label %55

55:                                               ; preds = %52
  %56 = load i32, i32* %10, align 4
  %57 = icmp slt i32 %56, 0
  br i1 %57, label %64, label %58

58:                                               ; preds = %55
  %59 = load i32, i32* %11, align 4
  %60 = icmp ne i32 %59, 0
  br i1 %60, label %61, label %65

61:                                               ; preds = %58
  %62 = load i32, i32* %11, align 4
  %63 = icmp ne i32 %62, 4096
  br i1 %63, label %64, label %65

64:                                               ; preds = %61, %55, %52, %49, %46, %27
  store i32 2, i32* %3, align 4
  br label %213

65:                                               ; preds = %61, %58
  %66 = load i32, i32* %8, align 4
  %67 = call i8* @buffer(i32 noundef %66) #4
  store i8* %67, i8** %12, align 8
  %68 = load i8*, i8** %12, align 8
  %69 = load i32, i32* %8, align 4
  %70 = sext i32 %69 to i64
  %71 = getelementptr inbounds i8, i8* %68, i64 %70
  %72 = load i32, i32* %11, align 4
  %73 = sext i32 %72 to i64
  %74 = getelementptr inbounds i8, i8* %71, i64 %73
  store i8* %74, i8** %13, align 8
  store i32 1, i32* %14, align 4
  store i32 0, i32* %15, align 4
  store double 0.000000e+00, double* %16, align 8
  %75 = load i8*, i8** %12, align 8
  %76 = getelementptr inbounds i8, i8* %75, i64 0
  store i8 1, i8* %76, align 1
  %77 = load i8*, i8** %12, align 8
  %78 = load i32, i32* %8, align 4
  %79 = sub nsw i32 %78, 1
  %80 = sext i32 %79 to i64
  %81 = getelementptr inbounds i8, i8* %77, i64 %80
  store i8 -83, i8* %81, align 1
  store i32 0, i32* %17, align 4
  br label %82

82:                                               ; preds = %195, %65
  %mpiso_request_pending50 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br i1 %mpiso_request_pending50, label %mpiso_wait_guard48, label %wait_end46

mpiso_wait_guard48:                               ; preds = %82
  %mpiso_sa_opt51 = load i1, i1* @mpisoSaOpt, align 1
  %mpiso_request_pse_path_constraint52 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  %mpiso_request_pse_path_hit53 = or i1 false, %mpiso_request_pse_path_constraint52
  br i1 %mpiso_sa_opt51, label %wait47, label %wait_end46

wait47:                                           ; preds = %mpiso_wait_guard48
  %wait_call49 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 3), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 3))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br label %wait_end46

wait_end46:                                       ; preds = %wait47, %mpiso_wait_guard48, %82
  %mpiso_request_pending5 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br i1 %mpiso_request_pending5, label %mpiso_wait_guard3, label %wait_end1

mpiso_wait_guard3:                                ; preds = %wait_end46
  %mpiso_sa_opt = load i1, i1* @mpisoSaOpt, align 1
  %mpiso_request_pse_path_constraint = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  %mpiso_request_pse_path_hit = or i1 false, %mpiso_request_pse_path_constraint
  br i1 %mpiso_sa_opt, label %wait2, label %wait_end1

wait2:                                            ; preds = %mpiso_wait_guard3
  %wait_call4 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 0), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 0))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br label %wait_end1

wait_end1:                                        ; preds = %wait2, %mpiso_wait_guard3, %wait_end46
  %83 = load i32, i32* %17, align 4
  %84 = load i32, i32* %9, align 4
  %85 = add nsw i32 %84, 10
  %86 = icmp slt i32 %83, %85
  br i1 %86, label %87, label %mpiso_loop_exit_wait_edge54

87:                                               ; preds = %wait_end1
  %88 = load i32, i32* %17, align 4
  %89 = icmp eq i32 %88, 10
  br i1 %89, label %90, label %93

90:                                               ; preds = %87
  %91 = call i32 @MPI_Barrier(%struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*)) #4
  %92 = call double @stamp() #4
  store double %92, double* %16, align 8
  br label %93

93:                                               ; preds = %90, %87
  %94 = load i32, i32* %6, align 4
  %95 = icmp eq i32 %94, 0
  br i1 %95, label %96, label %145

96:                                               ; preds = %93
  %97 = load i8*, i8** %12, align 8
  %98 = load i32, i32* %8, align 4
  %mpiso_finalize_wait_cond = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br i1 %mpiso_finalize_wait_cond, label %mpiso_finalize_wait, label %mpiso_finalize_wait_end

mpiso_finalize_wait:                              ; preds = %96
  %mpiso_finalize_wait_call = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 0), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 0))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br label %mpiso_finalize_wait_end

mpiso_finalize_wait_end:                          ; preds = %mpiso_finalize_wait, %96
  %99 = load i1, i1* @enableSymbolicExecutionOptimization, align 1
  br i1 %99, label %nonblocking_comm, label %original_comm

nonblocking_comm:                                 ; preds = %mpiso_finalize_wait_end
  %100 = call i32 @MPI_Isend(i8* %97, i32 %98, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 1, i32 1, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 0))
  store i1 true, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i32 0), align 1
  br label %continue_block

original_comm:                                    ; preds = %mpiso_finalize_wait_end
  %101 = call i32 @MPI_Send(i8* %97, i32 %98, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 1, i32 1, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*))
  br label %continue_block

continue_block:                                   ; preds = %original_comm, %nonblocking_comm
  %102 = load i8*, i8** %13, align 8
  store volatile i8 3, i8* %102, align 1
  %103 = load i32, i32* %14, align 4
  %104 = load i32, i32* %10, align 4
  %105 = call i32 @work(i32 noundef %103, i32 noundef %104) #4
  store i32 %105, i32* %14, align 4
  %mpiso_request_pending = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br i1 %mpiso_request_pending, label %mpiso_wait_guard, label %wait_end

mpiso_wait_guard:                                 ; preds = %continue_block
  %mpiso_path_constraint = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  br i1 %mpiso_path_constraint, label %wait, label %wait_end

wait:                                             ; preds = %mpiso_wait_guard
  %wait_call = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 0), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 0))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br label %wait_end

wait_end:                                         ; preds = %wait, %mpiso_wait_guard, %continue_block
  %106 = load i8*, i8** %12, align 8
  %107 = getelementptr inbounds i8, i8* %106, i64 0
  store i8 0, i8* %107, align 1
  %108 = load i8*, i8** %12, align 8
  %109 = load i32, i32* %8, align 4
  %mpiso_finalize_wait_cond23 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 1), align 1
  br i1 %mpiso_finalize_wait_cond23, label %mpiso_finalize_wait21, label %mpiso_finalize_wait_end20

mpiso_finalize_wait21:                            ; preds = %wait_end
  %mpiso_finalize_wait_call22 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 1), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 1))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 1), align 1
  br label %mpiso_finalize_wait_end20

mpiso_finalize_wait_end20:                        ; preds = %mpiso_finalize_wait21, %wait_end
  %110 = load i1, i1* @enableSymbolicExecutionOptimization, align 1
  br i1 %110, label %nonblocking_comm25, label %original_comm26

nonblocking_comm25:                               ; preds = %mpiso_finalize_wait_end20
  %111 = call i32 @MPI_Irecv(i8* %108, i32 %109, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 1, i32 2, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 1))
  store i1 true, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i32 1), align 1
  br label %continue_block24

original_comm26:                                  ; preds = %mpiso_finalize_wait_end20
  %112 = call i32 @MPI_Recv(i8* %108, i32 %109, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 1, i32 2, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_status_public_t* null)
  br label %continue_block24

continue_block24:                                 ; preds = %original_comm26, %nonblocking_comm25
  %113 = load i8*, i8** %13, align 8
  store volatile i8 4, i8* %113, align 1
  %114 = load i32, i32* %14, align 4
  %115 = load i32, i32* %10, align 4
  %116 = call i32 @work(i32 noundef %114, i32 noundef %115) #4
  store i32 %116, i32* %14, align 4
  %mpiso_request_pending18 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 1), align 1
  br i1 %mpiso_request_pending18, label %mpiso_wait_guard16, label %wait_end14

mpiso_wait_guard16:                               ; preds = %continue_block24
  %mpiso_path_constraint19 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  br i1 %mpiso_path_constraint19, label %wait15, label %wait_end14

wait15:                                           ; preds = %mpiso_wait_guard16
  %wait_call17 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 1), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 1))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 1), align 1
  br label %wait_end14

wait_end14:                                       ; preds = %wait15, %mpiso_wait_guard16, %continue_block24
  %117 = load i8*, i8** %12, align 8
  %118 = getelementptr inbounds i8, i8* %117, i64 0
  %119 = load i8, i8* %118, align 1
  %120 = zext i8 %119 to i32
  %121 = load i32, i32* %17, align 4
  %122 = mul nsw i32 2, %121
  %123 = add nsw i32 %122, 2
  %124 = trunc i32 %123 to i8
  %125 = zext i8 %124 to i32
  %126 = icmp ne i32 %120, %125
  %127 = zext i1 %126 to i32
  %128 = load i32, i32* %15, align 4
  %129 = add i32 %128, %127
  store i32 %129, i32* %15, align 4
  %130 = load i8*, i8** %12, align 8
  %131 = load i32, i32* %8, align 4
  %132 = sub nsw i32 %131, 1
  %133 = sext i32 %132 to i64
  %134 = getelementptr inbounds i8, i8* %130, i64 %133
  %135 = load i8, i8* %134, align 1
  %136 = zext i8 %135 to i32
  %137 = icmp ne i32 %136, 173
  %138 = zext i1 %137 to i32
  %139 = load i32, i32* %15, align 4
  %140 = add i32 %139, %138
  store i32 %140, i32* %15, align 4
  %141 = load i8*, i8** %12, align 8
  %142 = getelementptr inbounds i8, i8* %141, i64 0
  %143 = load i8, i8* %142, align 1
  %144 = add i8 %143, 1
  store i8 %144, i8* %142, align 1
  br label %194

145:                                              ; preds = %93
  %146 = load i8*, i8** %12, align 8
  %147 = load i32, i32* %8, align 4
  %mpiso_finalize_wait_cond36 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 2), align 1
  br i1 %mpiso_finalize_wait_cond36, label %mpiso_finalize_wait34, label %mpiso_finalize_wait_end33

mpiso_finalize_wait34:                            ; preds = %145
  %mpiso_finalize_wait_call35 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 2), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 2))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 2), align 1
  br label %mpiso_finalize_wait_end33

mpiso_finalize_wait_end33:                        ; preds = %mpiso_finalize_wait34, %145
  %148 = load i1, i1* @enableSymbolicExecutionOptimization, align 1
  br i1 %148, label %nonblocking_comm38, label %original_comm39

nonblocking_comm38:                               ; preds = %mpiso_finalize_wait_end33
  %149 = call i32 @MPI_Irecv(i8* %146, i32 %147, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 0, i32 1, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 2))
  store i1 true, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i32 2), align 1
  br label %continue_block37

original_comm39:                                  ; preds = %mpiso_finalize_wait_end33
  %150 = call i32 @MPI_Recv(i8* %146, i32 %147, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 0, i32 1, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_status_public_t* null)
  br label %continue_block37

continue_block37:                                 ; preds = %original_comm39, %nonblocking_comm38
  %151 = load i8*, i8** %13, align 8
  store volatile i8 4, i8* %151, align 1
  %152 = load i32, i32* %14, align 4
  %153 = load i32, i32* %10, align 4
  %154 = call i32 @work(i32 noundef %152, i32 noundef %153) #4
  store i32 %154, i32* %14, align 4
  %mpiso_request_pending31 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 2), align 1
  br i1 %mpiso_request_pending31, label %mpiso_wait_guard29, label %wait_end27

mpiso_wait_guard29:                               ; preds = %continue_block37
  %mpiso_path_constraint32 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  br i1 %mpiso_path_constraint32, label %wait28, label %wait_end27

wait28:                                           ; preds = %mpiso_wait_guard29
  %wait_call30 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 2), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 2))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 2), align 1
  br label %wait_end27

wait_end27:                                       ; preds = %wait28, %mpiso_wait_guard29, %continue_block37
  %155 = load i8*, i8** %12, align 8
  %156 = getelementptr inbounds i8, i8* %155, i64 0
  %157 = load i8, i8* %156, align 1
  %158 = zext i8 %157 to i32
  %159 = load i32, i32* %17, align 4
  %160 = mul nsw i32 2, %159
  %161 = add nsw i32 %160, 1
  %162 = trunc i32 %161 to i8
  %163 = zext i8 %162 to i32
  %164 = icmp ne i32 %158, %163
  %165 = zext i1 %164 to i32
  %166 = load i32, i32* %15, align 4
  %167 = add i32 %166, %165
  store i32 %167, i32* %15, align 4
  %168 = load i8*, i8** %12, align 8
  %169 = load i32, i32* %8, align 4
  %170 = sub nsw i32 %169, 1
  %171 = sext i32 %170 to i64
  %172 = getelementptr inbounds i8, i8* %168, i64 %171
  %173 = load i8, i8* %172, align 1
  %174 = zext i8 %173 to i32
  %175 = icmp ne i32 %174, 173
  %176 = zext i1 %175 to i32
  %177 = load i32, i32* %15, align 4
  %178 = add i32 %177, %176
  store i32 %178, i32* %15, align 4
  %179 = load i8*, i8** %12, align 8
  %180 = getelementptr inbounds i8, i8* %179, i64 0
  %181 = load i8, i8* %180, align 1
  %182 = add i8 %181, 1
  store i8 %182, i8* %180, align 1
  %183 = load i8*, i8** %12, align 8
  %184 = load i32, i32* %8, align 4
  %mpiso_finalize_wait_cond66 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br i1 %mpiso_finalize_wait_cond66, label %mpiso_finalize_wait64, label %mpiso_finalize_wait_end63

mpiso_finalize_wait64:                            ; preds = %wait_end27
  %mpiso_finalize_wait_call65 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 3), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 3))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br label %mpiso_finalize_wait_end63

mpiso_finalize_wait_end63:                        ; preds = %mpiso_finalize_wait64, %wait_end27
  %185 = load i1, i1* @enableSymbolicExecutionOptimization, align 1
  br i1 %185, label %nonblocking_comm68, label %original_comm69

nonblocking_comm68:                               ; preds = %mpiso_finalize_wait_end63
  %186 = call i32 @MPI_Isend(i8* %183, i32 %184, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 0, i32 2, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 3))
  store i1 true, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i32 3), align 1
  br label %continue_block67

original_comm69:                                  ; preds = %mpiso_finalize_wait_end63
  %187 = call i32 @MPI_Send(i8* %183, i32 %184, %struct.ompi_datatype_t* bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 0, i32 2, %struct.ompi_communicator_t* bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*))
  br label %continue_block67

continue_block67:                                 ; preds = %original_comm69, %nonblocking_comm68
  %188 = load i8*, i8** %13, align 8
  store volatile i8 3, i8* %188, align 1
  %189 = load i32, i32* %14, align 4
  %190 = load i32, i32* %10, align 4
  %191 = call i32 @work(i32 noundef %189, i32 noundef %190) #4
  store i32 %191, i32* %14, align 4
  %mpiso_request_pending44 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br i1 %mpiso_request_pending44, label %mpiso_wait_guard42, label %wait_end40

mpiso_wait_guard42:                               ; preds = %continue_block67
  %mpiso_path_constraint45 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  br i1 %mpiso_path_constraint45, label %wait41, label %wait_end40

wait41:                                           ; preds = %mpiso_wait_guard42
  %wait_call43 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 3), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 3))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br label %wait_end40

wait_end40:                                       ; preds = %wait41, %mpiso_wait_guard42, %continue_block67
  %192 = load i8*, i8** %12, align 8
  %193 = getelementptr inbounds i8, i8* %192, i64 0
  store i8 0, i8* %193, align 1
  br label %194

194:                                              ; preds = %wait_end40, %wait_end14
  br label %195

195:                                              ; preds = %194
  %196 = load i32, i32* %17, align 4
  %197 = add nsw i32 %196, 1
  store i32 %197, i32* %17, align 4
  br label %82, !llvm.loop !8

mpiso_loop_exit_wait_edge54:                      ; preds = %wait_end1
  %mpiso_request_pending59 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br i1 %mpiso_request_pending59, label %mpiso_wait_guard57, label %wait_end55

mpiso_wait_guard57:                               ; preds = %mpiso_loop_exit_wait_edge54
  %mpiso_sa_opt60 = load i1, i1* @mpisoSaOpt, align 1
  %mpiso_request_pse_path_constraint61 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  %mpiso_request_pse_path_hit62 = or i1 false, %mpiso_request_pse_path_constraint61
  br i1 %mpiso_sa_opt60, label %wait56, label %wait_end55

wait56:                                           ; preds = %mpiso_wait_guard57
  %wait_call58 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 3), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 3))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br label %wait_end55

wait_end55:                                       ; preds = %wait56, %mpiso_wait_guard57, %mpiso_loop_exit_wait_edge54
  br label %mpiso_loop_exit_wait_edge

mpiso_loop_exit_wait_edge:                        ; preds = %wait_end55
  %mpiso_request_pending10 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br i1 %mpiso_request_pending10, label %mpiso_wait_guard8, label %wait_end6

mpiso_wait_guard8:                                ; preds = %mpiso_loop_exit_wait_edge
  %mpiso_sa_opt11 = load i1, i1* @mpisoSaOpt, align 1
  %mpiso_request_pse_path_constraint12 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @mpisoPathConstraints, i32 0, i64 0), align 1
  %mpiso_request_pse_path_hit13 = or i1 false, %mpiso_request_pse_path_constraint12
  br i1 %mpiso_sa_opt11, label %wait7, label %wait_end6

wait7:                                            ; preds = %mpiso_wait_guard8
  %wait_call9 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 0), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 0))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br label %wait_end6

wait_end6:                                        ; preds = %wait7, %mpiso_wait_guard8, %mpiso_loop_exit_wait_edge
  br label %198

198:                                              ; preds = %wait_end6
  %199 = call i32 @MPI_Barrier(%struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*)) #4
  %200 = call double @stamp() #4
  %201 = load double, double* %16, align 8
  %202 = fsub double %200, %201
  store double %202, double* %18, align 8
  %203 = load i32, i32* %6, align 4
  %204 = load i32, i32* %15, align 4
  %205 = load i32, i32* %14, align 4
  %206 = load double, double* %18, align 8
  %207 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([38 x i8], [38 x i8]* @.str, i64 0, i64 0), i32 noundef %203, i32 noundef %204, i32 noundef %205, double noundef %206) #4
  %208 = load i8*, i8** %12, align 8
  call void @finish(i8* noundef %208) #4
  %mpiso_finalize_wait_cond73 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br i1 %mpiso_finalize_wait_cond73, label %mpiso_finalize_wait71, label %mpiso_finalize_wait_end70

mpiso_finalize_wait71:                            ; preds = %198
  %mpiso_finalize_wait_call72 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 3), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 3))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 3), align 1
  br label %mpiso_finalize_wait_end70

mpiso_finalize_wait_end70:                        ; preds = %mpiso_finalize_wait71, %198
  %mpiso_finalize_wait_cond77 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 2), align 1
  br i1 %mpiso_finalize_wait_cond77, label %mpiso_finalize_wait75, label %mpiso_finalize_wait_end74

mpiso_finalize_wait75:                            ; preds = %mpiso_finalize_wait_end70
  %mpiso_finalize_wait_call76 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 2), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 2))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 2), align 1
  br label %mpiso_finalize_wait_end74

mpiso_finalize_wait_end74:                        ; preds = %mpiso_finalize_wait75, %mpiso_finalize_wait_end70
  %mpiso_finalize_wait_cond81 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 1), align 1
  br i1 %mpiso_finalize_wait_cond81, label %mpiso_finalize_wait79, label %mpiso_finalize_wait_end78

mpiso_finalize_wait79:                            ; preds = %mpiso_finalize_wait_end74
  %mpiso_finalize_wait_call80 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 1), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 1))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 1), align 1
  br label %mpiso_finalize_wait_end78

mpiso_finalize_wait_end78:                        ; preds = %mpiso_finalize_wait79, %mpiso_finalize_wait_end74
  %mpiso_finalize_wait_cond85 = load i1, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br i1 %mpiso_finalize_wait_cond85, label %mpiso_finalize_wait83, label %mpiso_finalize_wait_end82

mpiso_finalize_wait83:                            ; preds = %mpiso_finalize_wait_end78
  %mpiso_finalize_wait_call84 = call i32 @MPI_Wait(%struct.ompi_request_t** getelementptr inbounds ([6 x %struct.ompi_request_t*], [6 x %struct.ompi_request_t*]* @globalRequest, i32 0, i64 0), %struct.ompi_status_public_t* getelementptr inbounds ([6 x %struct.ompi_status_public_t], [6 x %struct.ompi_status_public_t]* @globalStatus, i32 0, i64 0))
  store i1 false, i1* getelementptr inbounds ([6 x i1], [6 x i1]* @globalFlags, i32 0, i64 0), align 1
  br label %mpiso_finalize_wait_end82

mpiso_finalize_wait_end82:                        ; preds = %mpiso_finalize_wait83, %mpiso_finalize_wait_end78
  %209 = call i32 @MPI_Finalize() #4
  %210 = load i32, i32* %15, align 4
  %211 = icmp ne i32 %210, 0
  %212 = zext i1 %211 to i32
  store i32 %212, i32* %3, align 4
  br label %213

213:                                              ; preds = %mpiso_finalize_wait_end82, %64, %26
  %214 = load i32, i32* %3, align 4
  ret i32 %214
}

; Function Attrs: nocallback nofree nosync nounwind readnone speculatable willreturn
declare void @llvm.dbg.declare(metadata, metadata, metadata) #1

declare void @init(i32* noundef, i8*** noundef) #2

declare i32 @MPI_Comm_rank(%struct.ompi_communicator_t* noundef, i32* noundef) #2

declare i32 @MPI_Comm_size(%struct.ompi_communicator_t* noundef, i32* noundef) #2

; Function Attrs: nounwind readonly willreturn
declare i32 @atoi(i8* noundef) #3

declare i8* @buffer(i32 noundef) #2

declare i32 @MPI_Barrier(%struct.ompi_communicator_t* noundef) #2

declare double @stamp() #2

declare i32 @MPI_Send(i8* noundef, i32 noundef, %struct.ompi_datatype_t* noundef, i32 noundef, i32 noundef, %struct.ompi_communicator_t* noundef) #2

; Function Attrs: noinline nounwind uwtable
define internal i32 @work(i32 noundef %0, i32 noundef %1) #0 {
  %3 = alloca i32, align 4
  %4 = alloca i32, align 4
  %5 = alloca i32, align 4
  store i32 %0, i32* %3, align 4
  store i32 %1, i32* %4, align 4
  store i32 0, i32* %5, align 4
  br label %6

6:                                                ; preds = %17, %2
  %7 = load i32, i32* %5, align 4
  %8 = load i32, i32* %4, align 4
  %9 = icmp slt i32 %7, %8
  br i1 %9, label %10, label %20

10:                                               ; preds = %6
  %11 = load i32, i32* %3, align 4
  %12 = load i32, i32* %3, align 4
  %13 = lshr i32 %12, 13
  %14 = xor i32 %11, %13
  %15 = mul i32 %14, 1664525
  %16 = add i32 %15, 1013904223
  store i32 %16, i32* %3, align 4
  br label %17

17:                                               ; preds = %10
  %18 = load i32, i32* %5, align 4
  %19 = add nsw i32 %18, 1
  store i32 %19, i32* %5, align 4
  br label %6, !llvm.loop !10

20:                                               ; preds = %6
  %21 = load i32, i32* %3, align 4
  ret i32 %21
}

declare i32 @MPI_Recv(i8* noundef, i32 noundef, %struct.ompi_datatype_t* noundef, i32 noundef, i32 noundef, %struct.ompi_communicator_t* noundef, %struct.ompi_status_public_t* noundef) #2

declare i32 @printf(i8* noundef, ...) #2

declare void @finish(i8* noundef) #2

declare i32 @MPI_Finalize() #2

declare i32 @MPI_Irecv(i8*, i32, %struct.ompi_datatype_t*, i32, i32, %struct.ompi_communicator_t*, %struct.ompi_request_t**)

declare i32 @MPI_Isend(i8*, i32, %struct.ompi_datatype_t*, i32, i32, %struct.ompi_communicator_t*, %struct.ompi_request_t**)

declare i32 @MPI_Wait(%struct.ompi_request_t**, %struct.ompi_status_public_t*)

declare double @MPI_Wtime()

attributes #0 = { noinline nounwind uwtable "frame-pointer"="all" "min-legal-vector-width"="0" "no-builtins" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #1 = { nocallback nofree nosync nounwind readnone speculatable willreturn }
attributes #2 = { "frame-pointer"="all" "no-builtins" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #3 = { nounwind readonly willreturn "frame-pointer"="all" "no-builtins" "no-trapping-math"="true" "stack-protector-buffer-size"="8" "target-cpu"="x86-64" "target-features"="+cx8,+fxsr,+mmx,+sse,+sse2,+x87" "tune-cpu"="generic" }
attributes #4 = { nobuiltin "no-builtins" }
attributes #5 = { nobuiltin nounwind readonly willreturn "no-builtins" }

!llvm.ident = !{!0}
!llvm.module.flags = !{!1, !2, !3, !4, !5, !6, !7}

!0 = !{!"Ubuntu clang version 15.0.7"}
!1 = !{i32 7, !"Dwarf Version", i32 5}
!2 = !{i32 2, !"Debug Info Version", i32 3}
!3 = !{i32 1, !"wchar_size", i32 4}
!4 = !{i32 7, !"PIC Level", i32 2}
!5 = !{i32 7, !"PIE Level", i32 2}
!6 = !{i32 7, !"uwtable", i32 2}
!7 = !{i32 7, !"frame-pointer", i32 2}
!8 = distinct !{!8, !9}
!9 = !{!"llvm.loop.mustprogress"}
!10 = distinct !{!10, !9}
