import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:app/blocs/coach_portfolio/coach_portfolio_state.dart';
import 'package:app/data/models/coach_portfolio.dart';
import 'package:app/data/services/coach_portfolio_service.dart';

class CoachPortfolioCubit extends Cubit<CoachPortfolioState> {
  final CoachPortfolioService _service;

  CoachPortfolioCubit({CoachPortfolioService? service})
    : _service = service ?? CoachPortfolioService(),
      super(CoachPortfolioState.initial());

  Future<void> loadPortfolio() async {
    emit(state.copyWith(isLoading: true, error: null));

    try {
      final transformations = await _service.fetchTransformations();
      final certificates = await _service.fetchCertificates();
      emit(
        state.copyWith(
          isLoading: false,
          transformations: transformations,
          certificates: certificates,
        ),
      );
    } catch (error) {
      emit(state.copyWith(isLoading: false, error: error.toString()));
    }
  }

  Future<bool> addTransformation({
    required String title,
    String? description,
    String? imagePath,
    String? imageName,
  }) async {
    emit(state.copyWith(isSubmitting: true, error: null));

    try {
      final transformation = await _service.createTransformation(
        title: title,
        description: description,
        imagePath: imagePath,
        imageName: imageName,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          transformations: <CoachTransformation>[
            transformation,
            ...state.transformations,
          ],
        ),
      );
      return true;
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, error: error.toString()));
      return false;
    }
  }

  Future<void> deleteTransformation(int id) async {
    final updatedDeleting = {...state.deletingTransformations, id};
    emit(state.copyWith(deletingTransformations: updatedDeleting));

    try {
      await _service.deleteTransformation(id);
      final updatedTransformations = state.transformations
          .where((transformation) => transformation.id != id)
          .toList(growable: false);
      final cleanedDeleting = {...state.deletingTransformations};
      cleanedDeleting.remove(id);
      emit(
        state.copyWith(
          transformations: updatedTransformations,
          deletingTransformations: cleanedDeleting,
        ),
      );
    } catch (error) {
      final cleanedDeleting = {...state.deletingTransformations};
      cleanedDeleting.remove(id);
      emit(
        state.copyWith(
          error: error.toString(),
          deletingTransformations: cleanedDeleting,
        ),
      );
      rethrow;
    }
  }

  Future<bool> addCertificate({
    required String name,
    String? description,
    String? imagePath,
    String? imageName,
  }) async {
    emit(state.copyWith(isSubmitting: true, error: null));

    try {
      final certificate = await _service.createCertificate(
        name: name,
        description: description,
        imagePath: imagePath,
        imageName: imageName,
      );
      emit(
        state.copyWith(
          isSubmitting: false,
          certificates: <CoachCertificate>[certificate, ...state.certificates],
        ),
      );
      return true;
    } catch (error) {
      emit(state.copyWith(isSubmitting: false, error: error.toString()));
      return false;
    }
  }

  Future<void> deleteCertificate(int id) async {
    final updatedDeleting = {...state.deletingCertificates, id};
    emit(state.copyWith(deletingCertificates: updatedDeleting));

    try {
      await _service.deleteCertificate(id);
      final updatedCertificates = state.certificates
          .where((certificate) => certificate.id != id)
          .toList(growable: false);
      final cleanedDeleting = {...state.deletingCertificates};
      cleanedDeleting.remove(id);
      emit(
        state.copyWith(
          certificates: updatedCertificates,
          deletingCertificates: cleanedDeleting,
        ),
      );
    } catch (error) {
      final cleanedDeleting = {...state.deletingCertificates};
      cleanedDeleting.remove(id);
      emit(
        state.copyWith(
          error: error.toString(),
          deletingCertificates: cleanedDeleting,
        ),
      );
      rethrow;
    }
  }

  void clearError() {
    emit(state.copyWith(error: null));
  }
}
