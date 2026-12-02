/// The games shown at the top of the cheats screen.
enum GtaGame { vi, v }

/// A GTA V cheat. The same tokens work for Xbox and PS5.
class Gta5Cheat {
  final String name;
  final List<String> tokens;

  const Gta5Cheat(this.name, this.tokens);
}

const List<Gta5Cheat> gta5Cheats = [
  Gta5Cheat('Invincibility (5 minutes)', ['R', 'A', 'R', 'L', 'R', 'RB', 'R', 'L', 'A', 'Y']),
  Gta5Cheat('Max Health and Armor', ['B', 'LB', 'Y', 'RT', 'A', 'X', 'B', 'R', 'X', 'LB', 'LB', 'LB']),
  Gta5Cheat('Weapons and Ammo', ['Y', 'RT', 'L', 'LB', 'A', 'R', 'Y', 'D', 'X', 'LB', 'LB', 'LB']),
  Gta5Cheat('Raise Wanted Level', ['RB', 'RB', 'B', 'RT', 'L', 'R', 'L', 'R', 'L', 'R']),
  Gta5Cheat('Lower Wanted Level', ['RB', 'RB', 'B', 'RT', 'R', 'L', 'R', 'L', 'R', 'L']),
  Gta5Cheat('Super Jump', ['L', 'L', 'Y', 'Y', 'R', 'R', 'L', 'R', 'X', 'RB', 'RT']),
  Gta5Cheat('Fast Run', ['Y', 'L', 'R', 'R', 'LT', 'LB', 'X']),
  Gta5Cheat('Fast Swim', ['L', 'L', 'LB', 'R', 'R', 'RT', 'L', 'LT', 'R']),
  Gta5Cheat('Recharge Special Ability', ['A', 'A', 'X', 'RB', 'LB', 'A', 'R', 'L', 'A']),
  Gta5Cheat('Skyfall', ['LB', 'LT', 'RB', 'RT', 'L', 'R', 'L', 'R', 'LB', 'LT', 'RB', 'RT', 'L', 'R', 'L', 'R']),
  Gta5Cheat('Parachute', ['L', 'R', 'LB', 'LT', 'RB', 'RT', 'RT', 'L', 'L', 'R', 'LB']),
  Gta5Cheat('Drunk Mode', ['Y', 'R', 'R', 'L', 'R', 'X', 'B', 'L']),
  Gta5Cheat('Explosive Melee', ['R', 'L', 'A', 'Y', 'RB', 'B', 'B', 'B', 'LT']),
  Gta5Cheat('Explosive Bullets', ['R', 'X', 'A', 'L', 'RB', 'RT', 'L', 'R', 'R', 'LB', 'LB', 'LB']),
  Gta5Cheat('Flaming Bullets', ['LB', 'RB', 'X', 'RB', 'L', 'RT', 'RB', 'L', 'X', 'R', 'LB', 'LB']),
  Gta5Cheat('Slow Motion Aim', ['X', 'LT', 'RB', 'Y', 'L', 'X', 'LT', 'R', 'A']),
  Gta5Cheat('Slow Motion', ['Y', 'L', 'R', 'R', 'X', 'RT', 'RB']),
  Gta5Cheat('Moon Gravity', ['L', 'L', 'LB', 'RB', 'LB', 'R', 'L', 'LB', 'L']),
  Gta5Cheat('Slippery Cars', ['Y', 'RB', 'RB', 'L', 'RB', 'LB', 'RT', 'LB']),
  Gta5Cheat('Change Weather', ['RT', 'A', 'LB', 'LB', 'LT', 'LT', 'LT', 'X']),
  Gta5Cheat('Spawn Caddy', ['B', 'LB', 'L', 'RB', 'LT', 'A', 'RB', 'LB', 'B', 'A']),
  Gta5Cheat('Spawn Limo', ['RT', 'R', 'LT', 'L', 'L', 'RB', 'LB', 'B', 'R']),
  Gta5Cheat('Spawn Garbage Truck', ['B', 'RB', 'B', 'RB', 'L', 'L', 'RB', 'LB', 'B', 'R']),
  Gta5Cheat('Spawn BMX', ['L', 'L', 'R', 'R', 'L', 'R', 'X', 'B', 'Y', 'RB', 'RT']),
  Gta5Cheat('Spawn Sanchez', ['B', 'A', 'LB', 'B', 'B', 'LB', 'B', 'RB', 'RT', 'LT', 'LB', 'LB']),
  Gta5Cheat('Spawn PCJ 600', ['RB', 'R', 'L', 'R', 'RT', 'L', 'R', 'X', 'R', 'LT', 'LB', 'LB']),
  Gta5Cheat('Spawn Rapid GT', ['RT', 'RT', 'LB', 'B', 'R', 'LB', 'RB', 'R', 'L', 'B', 'RT']),
  Gta5Cheat('Spawn Comet', ['RB', 'B', 'RT', 'R', 'LB', 'LT', 'A', 'A', 'X', 'RB']),
  Gta5Cheat('Spawn Buzzard Helicopter', ['B', 'B', 'LB', 'B', 'B', 'B', 'LB', 'LT', 'RB', 'Y', 'B', 'Y']),
  Gta5Cheat('Spawn Crop Duster', ['R', 'L', 'RB', 'RB', 'RB', 'L', 'Y', 'Y', 'A', 'B', 'LB', 'LB']),
  Gta5Cheat('Spawn Stunt Plane', ['B', 'R', 'LB', 'LT', 'L', 'RB', 'LB', 'LB', 'L', 'L', 'A', 'Y']),
];