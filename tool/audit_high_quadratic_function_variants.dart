// ignore_for_file: avoid_print

void main() {
  const variantFloors = {
    'H-FN-12': 20,
    'H-FN-13': 96,
    'H-FN-14': 20,
    'H-FN-15': 36,
    'H-FN-16': 300,
    'H-FN-17': 300,
    'H-FN-18': 120,
    'H-FN-19': 160,
    'H-FN-20': 96,
    'H-FN-21': 126,
    'H-FN-22': 96,
    'H-FN-23': 180,
    'H-FN-24': 1080,
    'H-FN-25': 288,
    'H-FN-26': 150,
    'H-FN-27': 60,
    'H-FN-28': 24,
  };

  for (final entry in variantFloors.entries) {
    final status = entry.value >= 20 ? 'OK' : 'LOW';
    print(
      '${entry.key}: at least ${entry.value.toString().padLeft(3)} '
      'question variants [$status]',
    );
  }
}
