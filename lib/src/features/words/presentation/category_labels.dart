import 'package:flutter/material.dart';

String localizeCategory(String id) {
  switch (id) {
    case 'cities':
      return 'Şehirler';
    case 'foods':
      return 'Yemekler';
    case 'sports':
      return 'Sporlar';
    case 'words':
      return 'Kelimeler';
    case 'animals':
      return 'Hayvanlar';
    case 'movies':
      return 'Filmler';
    case 'technology':
      return 'Teknoloji';
    case 'professions':
      return 'Meslekler';
    case 'music':
      return 'Müzik';
    default:
      // bilinmeyenler için basit dönüştürme
      if (id.isEmpty) return 'Diğer';
      return id[0].toUpperCase() + id.substring(1);
  }
}

IconData categoryIcon(String id) {
  switch (id) {
    case 'cities':
      return Icons.location_city;
    case 'foods':
      return Icons.restaurant;
    case 'sports':
      return Icons.sports;
    case 'words':
      return Icons.auto_awesome;
    case 'animals':
      return Icons.pets;
    case 'movies':
      return Icons.movie;
    case 'technology':
      return Icons.memory;
    case 'professions':
      return Icons.badge;
    case 'music':
      return Icons.music_note;
    default:
      return Icons.category;
  }
}
