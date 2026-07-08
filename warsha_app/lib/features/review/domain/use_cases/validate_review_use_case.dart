/// Centralises review validation rules so the BLoC / Cubit does not embed
/// raw string comparisons.  Returns `null` on success or an error message
/// on failure.
class ValidateReviewUseCase {
  static const int minRating = 1;
  static const int maxRating = 5;
  static const int minCommentLength = 10;

  const ValidateReviewUseCase();

  /// Returns `null` if valid; a non-null error message string if invalid.
  String? call({required int rating, String? comment}) {
    if (rating < minRating || rating > maxRating) {
      return 'Rating must be between $minRating and $maxRating stars.';
    }

    if (comment != null &&
        comment.trim().isNotEmpty &&
        comment.trim().length < minCommentLength) {
      return 'Comment must be at least $minCommentLength characters.';
    }

    return null;
  }
}
