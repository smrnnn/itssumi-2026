import '../models/menu_item.dart';

String portionPercent(double? value) {
  if (value == null || !value.isFinite || value < 0) {
    return '—';
  }
  if (value > 0 && value < 0.01) {
    return '<0,01%';
  }
  return '${formatMenuNumber(value)}%';
}

double? portionBar(double? value) {
  if (value == null || !value.isFinite || value < 0) {
    return null;
  }
  return (value / 100).clamp(0.0, 1.0).toDouble();
}

String portionLabel(String key) => switch (key.toLowerCase()) {
  'energi' || 'energi_kkal' || 'energy' => 'Energi',
  'protein' || 'protein_g' => 'Protein',
  'lemak' || 'lemak_g' || 'fat' => 'Lemak',
  'karbohidrat' || 'karbohidrat_g' || 'carbohydrate' => 'Karbohidrat',
  'serat' || 'serat_g' || 'fiber' => 'Serat',
  _ => '',
};
