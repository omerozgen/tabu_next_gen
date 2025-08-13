import 'package:flutter_riverpod/flutter_riverpod.dart';

// Seçili kategorileri tutar (null kategori de desteklenir)
final selectedCategoriesProvider = StateProvider<Set<String?>>(
  (ref) => <String?>{},
);

// Özel liste (kullanıcı kelimeleri) için sentinelleşmiş kategori anahtarı
const String customCategoryKey = '__custom__';
