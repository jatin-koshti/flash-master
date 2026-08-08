import 'package:flutter/material.dart';

class Category {
  final String id;
  final String name;
  final int colorValue; // ARGB color integer
  final String iconName;
  final DateTime createdAt;

  Category({
    required this.id,
    required this.name,
    required this.colorValue,
    required this.iconName,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();

  Color get color => Color(colorValue);

  IconData get iconData {
    switch (iconName) {
      case 'code':
        return Icons.code_rounded;
      case 'language':
        return Icons.translate_rounded;
      case 'science':
        return Icons.science_rounded;
      case 'history':
        return Icons.auto_stories_rounded;
      case 'math':
        return Icons.functions_rounded;
      case 'art':
        return Icons.palette_rounded;
      case 'business':
        return Icons.business_center_rounded;
      case 'general':
      default:
        return Icons.folder_rounded;
    }
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'colorValue': colorValue,
      'iconName': iconName,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory Category.fromMap(Map<String, dynamic> map) {
    return Category(
      id: map['id'] as String,
      name: map['name'] as String,
      colorValue: map['colorValue'] as int,
      iconName: map['iconName'] as String,
      createdAt: map['createdAt'] != null
          ? DateTime.parse(map['createdAt'] as String)
          : DateTime.now(),
    );
  }

  Category copyWith({
    String? id,
    String? name,
    int? colorValue,
    String? iconName,
    DateTime? createdAt,
  }) {
    return Category(
      id: id ?? this.id,
      name: name ?? this.name,
      colorValue: colorValue ?? this.colorValue,
      iconName: iconName ?? this.iconName,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
