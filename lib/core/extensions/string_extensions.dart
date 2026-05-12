extension StringExtensions on String {
  bool get isBlank => trim().isEmpty;

  String takeFirst(int maxLength) {
    if (length <= maxLength) {
      return this;
    }

    return substring(0, maxLength);
  }
}
