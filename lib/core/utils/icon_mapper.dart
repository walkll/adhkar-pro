import 'package:flutter/material.dart';

/// Lookup table mapping JSON icon keys from `categories.json` to [IconData].
const Map<String, IconData> kCategoryIcons = <String, IconData>{
  'Icons.wb_sunny_outlined': Icons.wb_sunny_outlined,
  'Icons.nights_stay_outlined': Icons.nights_stay_outlined,
  'Icons.bedtime_outlined': Icons.bedtime_outlined,
  'Icons.wb_twilight_outlined': Icons.wb_twilight_outlined,
  'Icons.mosque_outlined': Icons.mosque_outlined,
  'Icons.access_time': Icons.access_time,
  'Icons.directions_car_outlined': Icons.directions_car_outlined,
  'Icons.restaurant_outlined': Icons.restaurant_outlined,
  'Icons.healing_outlined': Icons.healing_outlined,
  'Icons.favorite_border': Icons.favorite_border,
  'Icons.auto_awesome_outlined': Icons.auto_awesome_outlined,
  'Icons.shield_outlined': Icons.shield_outlined,
  'Icons.menu_book_outlined': Icons.menu_book_outlined,
  'Icons.volunteer_activism_outlined': Icons.volunteer_activism_outlined,
};

/// Resolves a string [key] into its corresponding Material [IconData].
///
/// Falls back to [Icons.star] when [key] is unknown or empty.
IconData iconFromKey(String key) => kCategoryIcons[key] ?? Icons.star;
