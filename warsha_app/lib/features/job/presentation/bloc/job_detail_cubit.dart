import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:warsha_app/features/job/data/models/job_model.dart';
import 'package:warsha_app/features/job/data/repositories/job_repository.dart';

abstract class JobDetailState extends Equatable {
  const JobDetailState();
  @override
  List<Object?> get props => [];
}

class JobDetailInitial extends JobDetailState {}
class JobDetailLoading extends JobDetailState {}

class JobDetailLoaded extends JobDetailState {
  final JobModel job;
  const JobDetailLoaded(this.job);
  @override
  List<Object?> get props => [job];
}

class JobDetailError extends JobDetailState {
  final String message;
  const JobDetailError(this.message);
  @override
  List<Object?> get props => [message];
}

class JobDetailCubit extends Cubit<JobDetailState> {
  final JobRepository _jobRepository;

  JobDetailCubit({required JobRepository jobRepository})
      : _jobRepository = jobRepository,
        super(JobDetailInitial());

  Future<void> loadJob(String id) async {
    emit(JobDetailLoading());
    final result = await _jobRepository.getJob(id);
    result.fold(
      (failure) => emit(JobDetailError(failure.message)),
      (job) => emit(JobDetailLoaded(job)),
    );
  }

  Future<void> updateStatus(String id, String status) async {
    final result = await _jobRepository.updateJobStatus(id, status);
    await result.fold(
      (failure) async => emit(JobDetailError(failure.message)),
      (_) async => await loadJob(id),
    );
  }

  Future<void> addNote(String id, String content) async {
    final result = await _jobRepository.addJobNote(id, content);
    await result.fold(
      (failure) async => emit(JobDetailError(failure.message)),
      (_) async => await loadJob(id),
    );
  }
}
