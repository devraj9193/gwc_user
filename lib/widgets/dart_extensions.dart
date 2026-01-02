extension Retry<T> on Future<T> Function() {
  Future<T> withRetries(int count) async {
    while (true) {
      try {
        final future = this();
        return await future;
      }
      catch (e) {
        if (count > 0) {
          count--;
        }
        else {
          rethrow;
        }
      }
    }
  }
}

extension StringExtension on String {
  String capitalize() {
    if (isEmpty) return this; // avoid crash
    return "${this[0].toUpperCase()}${substring(1).toLowerCase()}";
  }

  String toTitleCase() {
    if (trim().isEmpty) return this;

    return split(' ')
        .map((str) => str.trim().isEmpty ? "" : str.capitalize())
        .join(' ');
  }
}

