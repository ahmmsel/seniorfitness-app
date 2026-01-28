import 'package:equatable/equatable.dart';
import 'package:app/data/models/coach_portfolio.dart';

class CoachPortfolioState extends Equatable {
  final bool isLoading;
  final bool isSubmitting;
  final String? error;
  final List<CoachTransformation> transformations;
  final List<CoachCertificate> certificates;
  final Set<int> deletingTransformations;
  final Set<int> deletingCertificates;

  const CoachPortfolioState({
    this.isLoading = false,
    this.isSubmitting = false,
    this.error,
    this.transformations = const [],
    this.certificates = const [],
    this.deletingTransformations = const {},
    this.deletingCertificates = const {},
  });

  factory CoachPortfolioState.initial() {
    return const CoachPortfolioState();
  }

  bool isDeletingTransformation(int id) => deletingTransformations.contains(id);
  bool isDeletingCertificate(int id) => deletingCertificates.contains(id);

  CoachPortfolioState copyWith({
    bool? isLoading,
    bool? isSubmitting,
    String? error,
    List<CoachTransformation>? transformations,
    List<CoachCertificate>? certificates,
    Set<int>? deletingTransformations,
    Set<int>? deletingCertificates,
  }) {
    return CoachPortfolioState(
      isLoading: isLoading ?? this.isLoading,
      isSubmitting: isSubmitting ?? this.isSubmitting,
      error: error ?? this.error,
      transformations: transformations ?? this.transformations,
      certificates: certificates ?? this.certificates,
      deletingTransformations:
          deletingTransformations ?? this.deletingTransformations,
      deletingCertificates: deletingCertificates ?? this.deletingCertificates,
    );
  }

  @override
  List<Object?> get props => [
    isLoading,
    isSubmitting,
    error,
    transformations,
    certificates,
    deletingTransformations,
    deletingCertificates,
  ];
}
