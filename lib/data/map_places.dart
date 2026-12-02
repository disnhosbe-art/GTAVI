import 'package:flutter/material.dart';

/// Put your map image here (any ratio, it is stretched to the screen):
const String mapAsset = 'assets/images/leonida_map.jpg';

enum PlaceCategory { weapons, cars, safehouses, missions, stores, landmarks }

extension PlaceCategoryX on PlaceCategory {
  String get label {
    switch (this) {
      case PlaceCategory.weapons:
        return 'Weapons Shops';
      case PlaceCategory.cars:
        return 'Car Dealers';
      case PlaceCategory.safehouses:
        return 'Safehouses';
      case PlaceCategory.missions:
        return 'Missions';
      case PlaceCategory.stores:
        return 'Stores';
      case PlaceCategory.landmarks:
        return 'Landmarks';
    }
  }

  IconData get icon {
    switch (this) {
      case PlaceCategory.weapons:
        return Icons.gps_fixed;
      case PlaceCategory.cars:
        return Icons.directions_car;
      case PlaceCategory.safehouses:
        return Icons.home;
      case PlaceCategory.missions:
        return Icons.star;
      case PlaceCategory.stores:
        return Icons.attach_money;
      case PlaceCategory.landmarks:
        return Icons.account_balance;
    }
  }

  Color get color {
    switch (this) {
      case PlaceCategory.weapons:
        return const Color(0xFFFF2E93);
      case PlaceCategory.cars:
        return const Color(0xFF2D9CFF);
      case PlaceCategory.safehouses:
        return const Color(0xFFFF8A3D);
      case PlaceCategory.missions:
        return const Color(0xFF9B51E0);
      case PlaceCategory.stores:
        return const Color(0xFF2ECC71);
      case PlaceCategory.landmarks:
        return const Color(0xFFFFB020);
    }
  }
}

class MapPlace {
  final String name;
  final String tagline;
  final PlaceCategory category;

  /// Position on the map image as a fraction: 0.0 -> 1.0.
  /// fx = from the left, fy = from the top. (0.5, 0.5) = center.
  final double fx;
  final double fy;
  final String? image;
  final List<String> inside;

  const MapPlace({
    required this.name,
    required this.tagline,
    required this.category,
    required this.fx,
    required this.fy,
    this.image,
    this.inside = const [],
  });
}

/// SAMPLE places and positions. Replace with the real ones from the game.
const List<MapPlace> mapPlaces = [
  MapPlace(
    name: 'Ammu-Nation',
    tagline: 'Your local weapons store.',
    category: PlaceCategory.weapons,
    fx: 0.25,
    fy: 0.42,
    image: 'assets/images/places/ammunation.jpg',
    inside: ['Weapons', 'Ammunition', 'Accessories'],
  ),
  MapPlace(
    name: 'Gun Shop (sample 2)',
    tagline: 'Add description.',
    category: PlaceCategory.weapons,
    fx: 0.62,
    fy: 0.30,
    inside: ['Weapons', 'Ammunition'],
  ),
  MapPlace(
    name: 'Car Dealer (sample)',
    tagline: 'Buy and sell vehicles.',
    category: PlaceCategory.cars,
    fx: 0.55,
    fy: 0.15,
    inside: ['Sports cars', 'Classics'],
  ),
  MapPlace(
    name: 'Car Dealer (sample 2)',
    tagline: 'Add description.',
    category: PlaceCategory.cars,
    fx: 0.45,
    fy: 0.62,
    inside: ['Sedans', 'SUVs'],
  ),
  MapPlace(
    name: 'Safehouse (sample)',
    tagline: 'Save, rest and change outfits.',
    category: PlaceCategory.safehouses,
    fx: 0.30,
    fy: 0.72,
    inside: ['Save point', 'Wardrobe', 'Garage'],
  ),
  MapPlace(
    name: 'Mission Start (sample)',
    tagline: 'A story mission begins here.',
    category: PlaceCategory.missions,
    fx: 0.52,
    fy: 0.78,
    inside: ['Story mission'],
  ),
  MapPlace(
    name: 'Store (sample)',
    tagline: 'Rob it or shop in it.',
    category: PlaceCategory.stores,
    fx: 0.75,
    fy: 0.55,
    inside: ['Snacks', 'Cash register'],
  ),
  MapPlace(
    name: 'Landmark (sample)',
    tagline: 'A famous spot in Leonida.',
    category: PlaceCategory.landmarks,
    fx: 0.40,
    fy: 0.25,
    inside: ['Photo spot'],
  ),
];
