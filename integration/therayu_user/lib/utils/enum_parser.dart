T enumFromString<T extends Enum>(
    Iterable<T> values,
    String? value, {
      required T fallback,
    }) {
  if (value == null) return fallback;

  return values.firstWhere(
        (e) => e.name == value.toLowerCase(),
    orElse: () => fallback,
  );
}
