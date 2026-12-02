import 'dart:convert';
import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;

// ─────────────────────────────────────────────────────────────
//  MODELS
// ─────────────────────────────────────────────────────────────

enum CatalogTab { characters, cars, weapons }

extension CatalogTabX on CatalogTab {
  String get label => switch (this) {
    CatalogTab.characters => 'Characters',
    CatalogTab.cars => 'Cars',
    CatalogTab.weapons => 'Weapons',
  };

  IconData get icon => switch (this) {
    CatalogTab.characters => Icons.person_rounded,
    CatalogTab.cars => Icons.directions_car_rounded,
    CatalogTab.weapons => Icons.gps_fixed_rounded,
  };
}

class CatalogItem {
  final String title;
  final String description;

  /// Asset path (assets/...) wla URL (https://...).
  final String? image;

  /// Fin kantla9aw m3ah l-merra lwla.
  final String mission;

  const CatalogItem(this.title, this.description,
      [this.image, this.mission = '']);
}

// ─────────────────────────────────────────────────────────────
//  CONFIG
// ─────────────────────────────────────────────────────────────

/// Hot hna link dyal JSON dyalk (mital GitHub raw / Firebase Storage).
/// Ila khelitih khawi, l-app kat-khdem ghir b l-data lmahaliya.
///
/// Shkl dyal JSON:
/// [
///   {"tab": "characters", "title": "...", "description": "...",
///    "image": "https://...", "mission": "..."}
/// ]
const String _remoteCatalogUrl = '';

const _characters = 'assets/characters';
const _vehicles = 'assets/vehicles';
const _weapons = 'assets/weapons/';

const _vehicleTabs = {CatalogTab.cars};

final _imageExt = RegExp(r'\.(webp|png|jpe?g)$', caseSensitive: false);

/// hash (bla .webp) -> (tab, smiya, description, mission)
const Map<String, (CatalogTab, String, String, String)> _extraVehicles = {
  '2AEFE125DBFA31CDB59A472419AC97CA':
  (CatalogTab.cars, 'Thirsty Grouse', '', ''),
  // zid l-bqya hna, mital:
  // '2B2418590651BD261186E5705967B6CC':
  //     (CatalogTab.cars, 'Born Free Deviant', '', ''),
};

/// Smiya + description khassa b chi slaa7 (optional).
/// Key = smiyt l-fichier bla extension.
const Map<String, (String, String)> _weaponInfo = {
  'molotov': ('Molotov', 'Throwable. Burns everything.'),
  'hunting-knife': ('Hunting Knife', 'Quiet and sharp.'),
  'hawk-and-little-38': ('Hawk & Little .38', 'Compact revolver.'),
};

const _acronyms = {
  'adb', 'bzi', 'dsg', 'dw', 'drx', 'sm', 'sms', 'ff', 'sr', 'vf',
  'mcd', 'tmr', 'kvga', 'kz', 'edc', 'at', 'h', 'es', 'az', 'fra', 'pd',
};

// ─────────────────────────────────────────────────────────────
//  PUBLIC API
// ─────────────────────────────────────────────────────────────

final Map<CatalogTab, List<CatalogItem>> _cache = {};

/// L-screen khassha t-3ayet ghir 3la had function l-kol tabs.
/// 1) kat-jrreb t-jib mn net  2) ila failat, kat-khdem b data lmahaliya.
/// Ma-katrmi ta exception: dima kat-rje3 list.
Future<List<CatalogItem>> loadCatalog(CatalogTab tab) async {
  final cached = _cache[tab];
  if (cached != null) return cached;

  try {
    final remote = await _loadRemote(tab);
    if (remote.isNotEmpty) return _cache[tab] = remote;
  } catch (e) {
    debugPrint('Remote catalog failed: $e');
  }

  return _loadLocal(tab);
}

/// Mse7 l-cache (mital f pull-to-refresh).
void clearCatalogCache() => _cache.clear();

// ─────────────────────────────────────────────────────────────
//  REMOTE
// ─────────────────────────────────────────────────────────────

Future<List<CatalogItem>> _loadRemote(CatalogTab tab) async {
  if (_remoteCatalogUrl.isEmpty) return const [];

  final res = await http
      .get(Uri.parse(_remoteCatalogUrl))
      .timeout(const Duration(seconds: 10));
  if (res.statusCode != 200) throw Exception('HTTP ${res.statusCode}');

  final decoded = jsonDecode(utf8.decode(res.bodyBytes));
  if (decoded is! List) throw const FormatException('JSON must be a list');

  return [
    for (final e in decoded)
      if (e is Map && e['tab'] == tab.name)
        CatalogItem(
          (e['title'] ?? '').toString(),
          (e['description'] ?? '').toString(),
          e['image']?.toString(),
          (e['mission'] ?? '').toString(),
        ),
  ];
}

// ─────────────────────────────────────────────────────────────
//  LOCAL
// ─────────────────────────────────────────────────────────────

Future<List<CatalogItem>> _loadLocal(CatalogTab tab) async {
  final base = catalog[tab] ?? const <CatalogItem>[];
  try {
    if (tab == CatalogTab.weapons) return await _loadWeapons();
    if (!_vehicleTabs.contains(tab)) return base;
    return await _withExtraVehicles(tab, base);
  } catch (e) {
    debugPrint('Local catalog failed: $e');
    return base;
  }
}

Future<List<CatalogItem>> _withExtraVehicles(
    CatalogTab tab,
    List<CatalogItem> base,
    ) async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);

  final used = {
    for (final list in catalog.values)
      for (final item in list)
        if (item.image != null) item.image!,
  };

  final extras = manifest
      .listAssets()
      .where((path) =>
  path.startsWith('$_vehicles/') &&
      _imageExt.hasMatch(path) &&
      !used.contains(path))
      .toList()
    ..sort();

  final result = [...base];
  for (final path in extras) {
    final key = _fileKey(path);
    final info = _extraVehicles[key.toUpperCase()];
    if (info != null) {
      if (info.$1 == tab) {
        result.add(CatalogItem(info.$2, info.$3, path, info.$4));
      }
    } else if (kDebugMode && tab == CatalogTab.cars) {
      // FIX: substring(0, 6) kan-crashi ila smiya a9sar mn 6 7orouf
      final short = key.substring(0, math.min(6, key.length));
      result.add(CatalogItem('Unnamed $short', key, path));
    }
  }
  return result;
}

/// Kat-jib ga3 les images li f assets/weapons/ bohdha.
/// carbine-rifle.webp -> Carbine Rifle
Future<List<CatalogItem>> _loadWeapons() async {
  final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
  final paths = manifest
      .listAssets()
      .where((path) => path.startsWith(_weapons) && _imageExt.hasMatch(path))
      .toList()
    ..sort();

  return [
    for (final path in paths)
      CatalogItem(
        _weaponInfo[_fileKey(path)]?.$1 ?? _nameFromPath(path),
        _weaponInfo[_fileKey(path)]?.$2 ?? '',
        path,
      ),
  ];
}

// ─────────────────────────────────────────────────────────────
//  HELPERS
// ─────────────────────────────────────────────────────────────

String _fileKey(String path) {
  final file = path.split('/').last;
  final dot = file.lastIndexOf('.');
  return dot > 0 ? file.substring(0, dot) : file;
}

String _nameFromPath(String path) {
  return _fileKey(path)
      .split(RegExp(r'[-_ ]+'))
      .where((word) => word.isNotEmpty)
      .map((word) {
    final lower = word.toLowerCase();
    final hasDigit = RegExp(r'\d').hasMatch(lower);
    final hasLetter = RegExp(r'[a-z]').hasMatch(lower);
    if (_acronyms.contains(lower) || (hasDigit && hasLetter)) {
      return lower.toUpperCase();
    }
    return word[0].toUpperCase() + word.substring(1);
  }).join(' ');
}

// ─────────────────────────────────────────────────────────────
//  IMAGE WIDGET  (assets + net, bla crash)
//  Sta3mlo f screen: CatalogImage(item.image)
// ─────────────────────────────────────────────────────────────

class CatalogImage extends StatelessWidget {
  final String? path;
  final BoxFit fit;

  const CatalogImage(this.path, {super.key, this.fit = BoxFit.cover});

  @override
  Widget build(BuildContext context) {
    final p = path;
    if (p == null || p.isEmpty) return _fallback(Icons.image_not_supported_rounded);

    if (p.startsWith('http')) {
      return CachedNetworkImage(
        imageUrl: p,
        fit: fit,
        placeholder: (_, __) =>
        const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        errorWidget: (_, __, ___) => _fallback(Icons.broken_image_rounded),
      );
    }

    return Image.asset(
      p,
      fit: fit,
      errorBuilder: (_, __, ___) => _fallback(Icons.broken_image_rounded),
    );
  }

  Widget _fallback(IconData icon) =>
      Center(child: Icon(icon, color: Colors.white38, size: 32));
}

// ─────────────────────────────────────────────────────────────
//  LOCAL DATA (fallback)
// ─────────────────────────────────────────────────────────────

const Map<CatalogTab, List<CatalogItem>> catalog = {
  CatalogTab.characters: [
    CatalogItem(
      'Aldo Mendez',
      'A Vice City police captain who leads a tough task force and goes after Jason and Lucia.',
      '$_characters/aldo_mendez.webp',
      'Chapter 1: Tourist Trap',
    ),
    CatalogItem(
      'Andrea',
      "Part of Raul Bautista's crew. Handles comms and disguises for the bank job.",
      '$_characters/andrea.webp',
      'Chapter 3: Credit Check',
    ),
    CatalogItem(
      'Andres De Leon',
      'A wealthy Megamundo associate and acquaintance of Valentina.',
      '$_characters/andres-de-leon.webp',
      'Chapter 4: Adventures in Babysitting',
    ),
    CatalogItem(
      'Andy',
      'Gives Strangers & Freaks side missions in Leonida.',
      '$_characters/andy.webp',
      'Side mission: Climbing the Cellerichain',
    ),
    CatalogItem(
      'Arnold',
      "Brian Heder's longtime broker, who stops answering his calls.",
      '$_characters/arnold.webp',
      'Chapter 1: Hey Arnold!',
    ),
    CatalogItem(
      'Bae Luxe',
      'One half of the rap duo Real Dimez with Roxy, signed to Only Raw Records.',
      '$_characters/bae-luxe.webp',
      'Chapter 3: Top Billing',
    ),
    CatalogItem(
      'Benedict Halifax',
      'A "British" antiques dealer who works with Evelyn Andrews in Capri.',
      '$_characters/benedict-halifax.webp',
      'Chapter 3: Dubious Provenance',
    ),
    CatalogItem(
      'Billy',
      'Gives side jobs to Jason and Lucia in Leonida.',
      '$_characters/billy.webp',
      'Chapter 2 (optional): Thrillbillies',
    ),
    CatalogItem(
      'Boobie Ike',
      'A Vice City businessman with real estate, a strip club and a recording studio.',
      '$_characters/boobie-ike.webp',
      'Chapter 3: Welcome to Vice City',
    ),
    CatalogItem(
      'Brian Heder',
      "A veteran smuggler from the Keys who runs a boat yard. Jason's landlord.",
      '$_characters/brian-heder.webp',
      'Chapter 1: Lab Fees',
    ),
    CatalogItem(
      'Cal Hampton',
      "Jason's friend and Brian's associate. Listens to Coast Guard radio.",
      '$_characters/cal-hampton.webp',
      'Chapter 1: Gone Fishing',
    ),
    CatalogItem(
      'Donnie',
      'A pilot who flies drug runs for Brian Heder.',
      '$_characters/donnie.webp',
      'Chapter 1: Gone Fishing',
    ),
    CatalogItem(
      "Dre'Quan Priest",
      'A former street dealer who now runs the label Only Raw Records.',
      '$_characters/dre-quan-priest.webp',
      "Chapter 3: Dealer's Choice",
    ),
    CatalogItem(
      'Dunk',
      'A small-time drug dealer living in a trailer in Port Gellhorn.',
      '$_characters/dunk.webp',
      "Chapter 2: Girl's Trip",
    ),
    CatalogItem(
      'Evelyn Andrews',
      'Owner of Evelyn Andrews Antiques in Capri.',
      '$_characters/evelyn-andrews.webp',
      'Chapter 3: Dubious Provenance',
    ),
    CatalogItem(
      'Felipe',
      "The getaway driver in Raul Bautista's crew.",
      '$_characters/felipe.webp',
      'Chapter 3: Credit Check',
    ),
    CatalogItem(
      'Jason Duval',
      'One of the two playable protagonists. An ex-Army man who worked for drug runners in the Keys.',
      '$_characters/jason-duval.webp',
      'Chapter 1: Gone Fishing',
    ),
    CatalogItem(
      'Karim',
      "Handles the gear and tech in Raul Bautista's crew.",
      '$_characters/karim.webp',
      'Chapter 3: Credit Check',
    ),
    CatalogItem(
      'Katerina Rosselli',
      "Known as Kat. Lucia's former cellmate and Mattia's girlfriend.",
      '$_characters/katerina-rosselli.webp',
      'Chapter 1: Coming Home',
    ),
    CatalogItem(
      'Kenton',
      'Gives Strangers & Freaks side missions in Leonida.',
      '$_characters/kenton.webp',
      'Chapter 1: Island Dreams',
    ),
    CatalogItem(
      'Linda',
      'Manager of the Starlet Motel.',
      '$_characters/linda.webp',
      'Chapter 2: Overnight Charges',
    ),
    CatalogItem(
      'Lori Heder',
      "Brian Heder's wife, who works at the boat yard.",
      '$_characters/lori-heder.webp',
      'Chapter 1: Swamped',
    ),
    CatalogItem(
      'Lucia Caminos',
      "One of the two playable protagonists and Jason's partner.",
      '$_characters/lucia-caminos.webp',
      'Prologue',
    ),
    CatalogItem(
      'Macca the Gator',
      'A character from the in-game animated show Macca Friends.',
      '$_characters/macca-the-gator.webp',
    ),
    CatalogItem(
      'Mandy',
      "One of Brian Heder's tenants in the Keys.",
      '$_characters/mandy.webp',
      'Chapter 1: Pipework',
    ),
    CatalogItem(
      'Mattia Tauro',
      "Kat's wealthy boyfriend, connected to powerful people.",
      '$_characters/mattia-tauro.webp',
      'Chapter 1: Coming Home',
    ),
    CatalogItem(
      'Mia Caminos',
      "Lucia's mother, who runs her own business in Vice City.",
      '$_characters/mia-caminos.webp',
      'Chapter 3: Mami Knows Best',
    ),
    CatalogItem(
      'Moses',
      'A Port Gellhorn mechanic who buys stolen vehicles.',
      '$_characters/moses.webp',
      'Chapter 2: Moses',
    ),
    CatalogItem(
      'Nicole Park',
      'A security specialist who knows the systems of Sinfrontera National Bank.',
      '$_characters/nicole-park.webp',
      'Chapter 3: Security Expert',
    ),
    CatalogItem(
      'Petra Navarro',
      'Chief Operating Officer of Megamundo.',
      '$_characters/petra-navarro.webp',
      'Chapter 4: Party Hard',
    ),
    CatalogItem(
      'Phil',
      'Appears in an Ammu-Nation commercial in Trailer 2.',
      '$_characters/phil.webp',
    ),
    CatalogItem(
      'Randy',
      'A vehicle buyer who gives side missions.',
      '$_characters/randy.webp',
      'Chapter 3: Car Service',
    ),
    CatalogItem(
      'Raul Bautista',
      'A seasoned bank robber who recruits talent for risky jobs.',
      '$_characters/raul-bautista.webp',
      'Chapter 3: Car Service',
    ),
    CatalogItem(
      'Raymond',
      'Appears to run a drug house and is linked to the San4San gang.',
      '$_characters/raymond.webp',
      'Chapter 3: Bricked Up',
    ),
    CatalogItem(
      'Rosebud',
      'A marine rights activist from Dodos Rising who gives side missions.',
      '$_characters/rosebud.webp',
    ),
    CatalogItem(
      'Roxy',
      'One half of the rap duo Real Dimez with Bae-Luxe.',
      '$_characters/roxy.webp',
      'Chapter 3: Top Billing',
    ),
    CatalogItem(
      'Rudi',
      'Mentioned in a "RIP Rudi" post in Trailer 1.',
      '$_characters/rudi.webp',
    ),
    CatalogItem(
      'Shirley',
      "Jason's neighbor in Key Lento.",
      '$_characters/shirley.webp',
      "Chapter 1 (optional): Get Shirley's Rum",
    ),
    CatalogItem(
      'Stefanie',
      'A social worker for the Leonida Department of Corrections.',
      '$_characters/stefanie.webp',
    ),
    CatalogItem(
      'Tomas Caminos',
      "A member of Lucia's family.",
      '$_characters/tomas-caminos.webp',
    ),
    CatalogItem(
      'Tyrone',
      'Gives Strangers & Freaks side missions in Leonida.',
      '$_characters/tyrone.webp',
      'Chapter 3: Here, Kitty Kitty',
    ),
    CatalogItem(
      'Valentina',
      'Hires Jason and Lucia to escort Andres de Leon.',
      '$_characters/valentina.webp',
      'Chapter 3: Credit Check',
    ),
    CatalogItem(
      'Vicki',
      'Lives at the Starlet Motel and works at the Delights club.',
      '$_characters/vicki.webp',
      "Chapter 2: Girl's Trip",
    ),
    CatalogItem(
      'Wyman',
      "Runs Wyman's World Auto Salvage Co.",
      '$_characters/wyman.webp',
      'Chapter 2: Coffee Break',
    ),
    CatalogItem(
      'Yago',
      'A street racer.',
      '$_characters/yago.webp',
      "Chapter 3: Dealer's Choice",
    ),
  ],
  CatalogTab.cars: [
    CatalogItem('Pegasi Torero XO', 'Supercar. Pure power.', '$_vehicles/1.webp'),
    CatalogItem('Declasse Impaler', 'Classic. Timeless.', '$_vehicles/2.webp'),
    CatalogItem('Maibatsu Boomazoom', 'Add description.', '$_vehicles/3.webp'),
    CatalogItem('MTL Pumper', 'Add description.', '$_vehicles/4.webp'),
    CatalogItem('Interstate Ambulance', 'Add description.', '$_vehicles/6.webp'),
    CatalogItem('Albany Alpha', '', '$_vehicles/7.webp'),
    CatalogItem('Albany Manana', '', '$_vehicles/8.webp'),
    CatalogItem('Annis Elegy Retro Custom', '', '$_vehicles/9.webp'),
    CatalogItem('Bravado Banshee', '', '$_vehicles/10.webp'),
    CatalogItem('Declasse Mamba GT', '', '$_vehicles/11.webp'),
    CatalogItem('Dinka Blista Compact', '', '$_vehicles/12.webp'),
    CatalogItem('Emperor Vectre', '', '$_vehicles/13.webp'),
    CatalogItem('Grotti Carbonizzare', '', '$_vehicles/14.webp'),
    CatalogItem("'95 Grotti Cheetah", '', '$_vehicles/15.webp'),
    CatalogItem('Grotti Cheetah Classic', '', '$_vehicles/16.webp'),
    CatalogItem('Grotti Furia', '', '$_vehicles/17.webp'),
    CatalogItem('Invetero Coquette', '', '$_vehicles/18.webp'),
    CatalogItem('Invetero Coquette D10', '', '$_vehicles/19.webp'),
    CatalogItem('Karin Futo', '', '$_vehicles/20.webp'),
    CatalogItem('Maibatsu Penumbra', '', '$_vehicles/21.webp'),
    CatalogItem('Obey Omnis e-GT', '', '$_vehicles/22.webp'),
    CatalogItem('Pegassi Tempesta', '', '$_vehicles/23.webp'),
    // ... baqi l cars (mn Pegassi Zorrusso l tahta) b7al ma homa
  ],
};