; ModuleID = '<stdin>'
source_filename = "llvm-link"
target datalayout = "e-m:e-p270:32:32-p271:32:32-p272:64:64-i64:64-f80:128-n8:16:32:64-S128"
target triple = "x86_64-pc-linux-gnu"

%struct.ompi_predefined_communicator_t = type opaque
%struct.ompi_predefined_datatype_t = type opaque
%struct.ompi_communicator_t = type opaque
%struct.ompi_datatype_t = type opaque
%struct.ompi_status_public_t = type { i32, i32, i32, i32, i64 }

@ompi_mpi_comm_world = external global %struct.ompi_predefined_communicator_t, align 1
@ompi_mpi_byte = external global %struct.ompi_predefined_datatype_t, align 1
@.str = private unnamed_addr constant [38 x i8] c"rank=%d bad=%u state=%u seconds=%.9f\0A\00", align 1

; Function Attrs: noinline nounwind uwtable
define dso_local i32 @main(i32 noundef %0, i8** noundef %1) #0 {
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
  br label %205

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
  br label %205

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

82:                                               ; preds = %187, %65
  %83 = load i32, i32* %17, align 4
  %84 = load i32, i32* %9, align 4
  %85 = add nsw i32 %84, 10
  %86 = icmp slt i32 %83, %85
  br i1 %86, label %87, label %190

87:                                               ; preds = %82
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
  br i1 %95, label %96, label %141

96:                                               ; preds = %93
  %97 = load i8*, i8** %12, align 8
  %98 = load i32, i32* %8, align 4
  %99 = call i32 @MPI_Send(i8* noundef %97, i32 noundef %98, %struct.ompi_datatype_t* noundef bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 noundef 1, i32 noundef 1, %struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*)) #4
  %100 = load i8*, i8** %13, align 8
  store volatile i8 3, i8* %100, align 1
  %101 = load i32, i32* %14, align 4
  %102 = load i32, i32* %10, align 4
  %103 = call i32 @work(i32 noundef %101, i32 noundef %102) #4
  store i32 %103, i32* %14, align 4
  %104 = load i8*, i8** %12, align 8
  %105 = getelementptr inbounds i8, i8* %104, i64 0
  store i8 0, i8* %105, align 1
  %106 = load i8*, i8** %12, align 8
  %107 = load i32, i32* %8, align 4
  %108 = call i32 @MPI_Recv(i8* noundef %106, i32 noundef %107, %struct.ompi_datatype_t* noundef bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 noundef 1, i32 noundef 2, %struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_status_public_t* noundef null) #4
  %109 = load i8*, i8** %13, align 8
  store volatile i8 4, i8* %109, align 1
  %110 = load i32, i32* %14, align 4
  %111 = load i32, i32* %10, align 4
  %112 = call i32 @work(i32 noundef %110, i32 noundef %111) #4
  store i32 %112, i32* %14, align 4
  %113 = load i8*, i8** %12, align 8
  %114 = getelementptr inbounds i8, i8* %113, i64 0
  %115 = load i8, i8* %114, align 1
  %116 = zext i8 %115 to i32
  %117 = load i32, i32* %17, align 4
  %118 = mul nsw i32 2, %117
  %119 = add nsw i32 %118, 2
  %120 = trunc i32 %119 to i8
  %121 = zext i8 %120 to i32
  %122 = icmp ne i32 %116, %121
  %123 = zext i1 %122 to i32
  %124 = load i32, i32* %15, align 4
  %125 = add i32 %124, %123
  store i32 %125, i32* %15, align 4
  %126 = load i8*, i8** %12, align 8
  %127 = load i32, i32* %8, align 4
  %128 = sub nsw i32 %127, 1
  %129 = sext i32 %128 to i64
  %130 = getelementptr inbounds i8, i8* %126, i64 %129
  %131 = load i8, i8* %130, align 1
  %132 = zext i8 %131 to i32
  %133 = icmp ne i32 %132, 173
  %134 = zext i1 %133 to i32
  %135 = load i32, i32* %15, align 4
  %136 = add i32 %135, %134
  store i32 %136, i32* %15, align 4
  %137 = load i8*, i8** %12, align 8
  %138 = getelementptr inbounds i8, i8* %137, i64 0
  %139 = load i8, i8* %138, align 1
  %140 = add i8 %139, 1
  store i8 %140, i8* %138, align 1
  br label %186

141:                                              ; preds = %93
  %142 = load i8*, i8** %12, align 8
  %143 = load i32, i32* %8, align 4
  %144 = call i32 @MPI_Recv(i8* noundef %142, i32 noundef %143, %struct.ompi_datatype_t* noundef bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 noundef 0, i32 noundef 1, %struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*), %struct.ompi_status_public_t* noundef null) #4
  %145 = load i8*, i8** %13, align 8
  store volatile i8 4, i8* %145, align 1
  %146 = load i32, i32* %14, align 4
  %147 = load i32, i32* %10, align 4
  %148 = call i32 @work(i32 noundef %146, i32 noundef %147) #4
  store i32 %148, i32* %14, align 4
  %149 = load i8*, i8** %12, align 8
  %150 = getelementptr inbounds i8, i8* %149, i64 0
  %151 = load i8, i8* %150, align 1
  %152 = zext i8 %151 to i32
  %153 = load i32, i32* %17, align 4
  %154 = mul nsw i32 2, %153
  %155 = add nsw i32 %154, 1
  %156 = trunc i32 %155 to i8
  %157 = zext i8 %156 to i32
  %158 = icmp ne i32 %152, %157
  %159 = zext i1 %158 to i32
  %160 = load i32, i32* %15, align 4
  %161 = add i32 %160, %159
  store i32 %161, i32* %15, align 4
  %162 = load i8*, i8** %12, align 8
  %163 = load i32, i32* %8, align 4
  %164 = sub nsw i32 %163, 1
  %165 = sext i32 %164 to i64
  %166 = getelementptr inbounds i8, i8* %162, i64 %165
  %167 = load i8, i8* %166, align 1
  %168 = zext i8 %167 to i32
  %169 = icmp ne i32 %168, 173
  %170 = zext i1 %169 to i32
  %171 = load i32, i32* %15, align 4
  %172 = add i32 %171, %170
  store i32 %172, i32* %15, align 4
  %173 = load i8*, i8** %12, align 8
  %174 = getelementptr inbounds i8, i8* %173, i64 0
  %175 = load i8, i8* %174, align 1
  %176 = add i8 %175, 1
  store i8 %176, i8* %174, align 1
  %177 = load i8*, i8** %12, align 8
  %178 = load i32, i32* %8, align 4
  %179 = call i32 @MPI_Send(i8* noundef %177, i32 noundef %178, %struct.ompi_datatype_t* noundef bitcast (%struct.ompi_predefined_datatype_t* @ompi_mpi_byte to %struct.ompi_datatype_t*), i32 noundef 0, i32 noundef 2, %struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*)) #4
  %180 = load i8*, i8** %13, align 8
  store volatile i8 3, i8* %180, align 1
  %181 = load i32, i32* %14, align 4
  %182 = load i32, i32* %10, align 4
  %183 = call i32 @work(i32 noundef %181, i32 noundef %182) #4
  store i32 %183, i32* %14, align 4
  %184 = load i8*, i8** %12, align 8
  %185 = getelementptr inbounds i8, i8* %184, i64 0
  store i8 0, i8* %185, align 1
  br label %186

186:                                              ; preds = %141, %96
  br label %187

187:                                              ; preds = %186
  %188 = load i32, i32* %17, align 4
  %189 = add nsw i32 %188, 1
  store i32 %189, i32* %17, align 4
  br label %82, !llvm.loop !8

190:                                              ; preds = %82
  %191 = call i32 @MPI_Barrier(%struct.ompi_communicator_t* noundef bitcast (%struct.ompi_predefined_communicator_t* @ompi_mpi_comm_world to %struct.ompi_communicator_t*)) #4
  %192 = call double @stamp() #4
  %193 = load double, double* %16, align 8
  %194 = fsub double %192, %193
  store double %194, double* %18, align 8
  %195 = load i32, i32* %6, align 4
  %196 = load i32, i32* %15, align 4
  %197 = load i32, i32* %14, align 4
  %198 = load double, double* %18, align 8
  %199 = call i32 (i8*, ...) @printf(i8* noundef getelementptr inbounds ([38 x i8], [38 x i8]* @.str, i64 0, i64 0), i32 noundef %195, i32 noundef %196, i32 noundef %197, double noundef %198) #4
  %200 = load i8*, i8** %12, align 8
  call void @finish(i8* noundef %200) #4
  %201 = call i32 @MPI_Finalize() #4
  %202 = load i32, i32* %15, align 4
  %203 = icmp ne i32 %202, 0
  %204 = zext i1 %203 to i32
  store i32 %204, i32* %3, align 4
  br label %205

205:                                              ; preds = %190, %64, %26
  %206 = load i32, i32* %3, align 4
  ret i32 %206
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
