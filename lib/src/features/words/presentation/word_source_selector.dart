import 'package:flutter/material.dart';
// ignore_for_file: unused_import
import '../../play/application/play_providers.dart';

// Eski kaynak seçici kaldırıldı; geriye dönük importları kırmamak için boş bir widget döndürülür.
class WordSourceSelector extends StatelessWidget {
  const WordSourceSelector({
    super.key,
    this.dense = false,
    this.selected,
    this.onChanged,
  });
  final bool dense;
  final dynamic selected;
  final dynamic onChanged;

  @override
  Widget build(BuildContext context) {
    return const SizedBox.shrink();
  }
}
