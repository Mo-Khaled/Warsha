/// Formats a stored plate number ("letters numbers", e.g. "أ ب ج 1234")
/// for display, spacing out the individual Arabic letters so the plate reads
/// like a physical Egyptian plate instead of a run-together word.
String formatPlateNumber(String? raw) {
  if (raw == null) return '';
  final trimmed = raw.trim();
  if (trimmed.isEmpty) return '';

  final parts = trimmed.split(RegExp(r'\s+'));
  if (parts.length < 2) return trimmed;

  final numbers = parts.last;
  final letters = parts.sublist(0, parts.length - 1).join();
  final spacedLetters = letters.split('').join(' ');

  return '$spacedLetters  $numbers';
}
