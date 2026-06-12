part of 'review_bloc.dart';

sealed class ReviewEvent extends Equatable {
  const ReviewEvent();

  @override
  List<Object> get props => [];
}

final class UserDropPathReview extends ReviewEvent {
  final String path;
  const UserDropPathReview({required this.path});
}

final class ScanModuleLevel extends ReviewEvent {
  final List<File> filesToAnalyze;
  const ScanModuleLevel({required this.filesToAnalyze});
}
