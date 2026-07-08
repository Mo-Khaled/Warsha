import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/core/error/failures.dart';
import 'package:warsha_app/features/job/data/models/job_model.dart';
import 'package:warsha_app/features/job/data/repositories/job_repository.dart';

abstract class JobListState extends Equatable {
  const JobListState();
  @override
  List<Object?> get props => [];
}

class JobListInitial extends JobListState {}
class JobListLoading extends JobListState {}

class JobListLoaded extends JobListState {
  final List<JobModel> jobs;
  const JobListLoaded(this.jobs);
  @override
  List<Object?> get props => [jobs];
}

class JobListError extends JobListState {
  final String message;
  const JobListError(this.message);
  @override
  List<Object?> get props => [message];
}

class JobListCubit extends Cubit<JobListState> {
  final JobRepository _jobRepository;

  JobListCubit({required JobRepository jobRepository})
      : _jobRepository = jobRepository,
        super(JobListInitial());

  Future<void> loadMyJobs() async {
    emit(JobListLoading());
    final result = await _jobRepository.getMyJobs();
    result.fold(
      (failure) => emit(JobListError(failure.message)),
      (jobs) => emit(JobListLoaded(jobs)),
    );
  }

  Future<void> loadWorkshopJobs() async {
    emit(JobListLoading());
    final result = await _jobRepository.getWorkshopJobs();
    result.fold(
      (failure) {
        if (failure is NotFoundFailure) {
          emit(const JobListLoaded([]));
        } else {
          emit(JobListError(failure.message));
        }
      },
      (jobs) => emit(JobListLoaded(jobs)),
    );
  }
}
