/// Petits outils pour lire le JSON renvoyé par Supabase.

DateTime? parseDate(Object? value) {
  if (value == null) return null;
  return DateTime.parse(value as String);
}

double? parseDouble(Object? value) => (value as num?)?.toDouble();
