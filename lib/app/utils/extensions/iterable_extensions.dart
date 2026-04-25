extension IterableExtensions<T> on Iterable<T> {
  T? safeFirstWhere(bool Function(T) test) {
    for (var element in this) {
      if (test(element)) return element;
    }
    return null;
  }
}
