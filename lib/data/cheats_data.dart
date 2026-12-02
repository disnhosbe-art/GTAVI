enum ConsolePlatform { xbox, ps5 }

/// dpad: U = Up, D = Down, L = Left, R = Right.
/// Enter with the phone open, holding LB + RB (PS5: L1 + R1).
/// Cheats unlock after the main story + each requirement below.
/// Source: gamesradar.com GTA 6 cheats list. Verify in-game.
///
/// Optional `keys`: full custom sequence that replaces the default
/// "LB RB + dpad" display. Tokens: A B X Y LB RB LT RT U D L R
/// e.g. keys: ['Y', 'RT', 'A', 'LB', 'L']
class Cheat {
  final String name;
  final String dpad;
  final String unlock;
  final bool confirmed;
  final List<String>? keys;

  const Cheat({
    required this.name,
    required this.dpad,
    required this.unlock,
    required this.confirmed,
    this.keys,
  });
}

const List<Cheat> cheats = [
  // Player
  Cheat(
    name: r'$250,000 Money',
    dpad: 'URDLULDR',
    unlock: 'Finish the main story',
    confirmed: true,
  ),
  Cheat(
    name: 'Drunk',
    dpad: 'ULRUULRULR',
    unlock: r'Spend $2,500 on alcohol',
    confirmed: true,
  ),
  Cheat(
    name: 'Raise Heat Level',
    dpad: 'LDRDUDU',
    unlock: 'Lose a 3-star Wanted Level 25 times',
    confirmed: true,
  ),
  Cheat(
    name: 'Raise Wanted Level',
    dpad: 'LDRDURU',
    unlock: 'Lose a 3-star Wanted Level 50 times',
    confirmed: true,
  ),
  Cheat(
    name: 'Unlimited Focus',
    dpad: 'DUUDUDUDUR',
    unlock: 'Finish the main story',
    confirmed: true,
  ),
  Cheat(
    name: 'No Fall Damage',
    dpad: 'DUUUUUUUD',
    unlock: 'Survive 20 falls from 40 feet',
    confirmed: true,
  ),
  Cheat(
    name: 'Parachute',
    dpad: 'RULURULUR',
    unlock: 'Complete 50 skydives or base jumps from 300+ feet',
    confirmed: true,
  ),
  Cheat(
    name: 'Body Armor',
    dpad: 'DULUUUUUDD',
    unlock: 'Complete 100 workouts',
    confirmed: true,
  ),
  Cheat(
    name: 'Repair Vehicle',
    dpad: 'RDDRDRRD',
    unlock: 'Win 10 races at Gellhorn Raceway, Thrillbilly Mud Club and Boone Speedway',
    confirmed: true,
  ),
  Cheat(
    name: 'Unlimited Nitrous',
    dpad: 'RDDRDRRL',
    unlock: 'Complete 50 stunt jumps',
    confirmed: true,
  ),
  // Combat
  Cheat(
    name: 'Max Ammo',
    dpad: 'DURDLLUUDL',
    unlock: 'Win 25 Bronze or higher medals at shooting ranges',
    confirmed: true,
  ),
  Cheat(
    name: 'Infinite Ammo',
    dpad: 'DURDLLUDDD',
    unlock: 'Win 25 Silver or higher medals at shooting ranges',
    confirmed: true,
  ),
  Cheat(
    name: 'No Reload',
    dpad: 'DURDLLUDDU',
    unlock: 'Win 25 Gold medals at shooting ranges',
    confirmed: true,
  ),
  Cheat(
    name: 'All Explosive Weapons',
    dpad: 'RULURULUL',
    unlock: 'Throw 100 grenades',
    confirmed: true,
  ),
  Cheat(
    name: 'Incendiary Ammo',
    dpad: 'DURDLDURDD',
    unlock: 'Burn 100 enemies with fire damage',
    confirmed: true,
  ),
  Cheat(
    name: 'Exploding Bottles',
    dpad: 'DULLRDDUL',
    unlock: 'Throw 100 molotovs',
    confirmed: true,
  ),
  Cheat(
    name: 'Explosive Shotgun',
    dpad: 'DURDLDURDL',
    unlock: 'Hit 100 enemies with explosive damage',
    confirmed: true,
  ),
  Cheat(
    name: 'Hauners H-AT',
    dpad: 'RULURULUU',
    unlock: 'Blow up 100 vehicles',
    confirmed: true,
  ),
  Cheat(
    name: 'Attack Force',
    dpad: 'DULLRDDUD',
    unlock: 'Finish the main story',
    confirmed: true,
  ),
  Cheat(
    name: 'Exploding Balls',
    dpad: 'DULLRDDUR',
    unlock: 'Hit 20 enemies with explosive damage',
    confirmed: true,
  ),
  Cheat(
    name: 'Vehicle Force',
    dpad: 'DULLRDLUD',
    unlock: 'Kill 25 enemies or civilians with a vehicle',
    confirmed: true,
  ),
  // Environment
  Cheat(
    name: 'Move Time Forward',
    dpad: 'DRUDRUU',
    unlock: 'Find 10 collectible watches',
    confirmed: true,
  ),
  Cheat(
    name: 'Pause Time of Day',
    dpad: 'DRUDRUL',
    unlock: 'Find 20 collectible watches',
    confirmed: true,
  ),
  Cheat(
    name: 'Cycle Weather',
    dpad: 'DRUDRUR',
    unlock: 'Reveal the entire map',
    confirmed: true,
  ),
  // Vehicles
  Cheat(
    name: 'Interstate Ambulance',
    dpad: 'LURDLRRR',
    unlock: 'Discover it in the Progress menu',
    confirmed: true,
  ),
  Cheat(
    name: 'Airboat 09',
    dpad: 'LURDLDUR',
    unlock: 'Complete 5 survival challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Bravado Banshee',
    dpad: 'LURDLRUL',
    unlock: 'Complete all combat challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Tuff BMX',
    dpad: 'LURDLLUR',
    unlock: 'Complete 5 fitness challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Maibatsu Boomazoom',
    dpad: 'LURDLLUL',
    unlock: 'Complete 5 shopping challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Nagasaki Carbon RS',
    dpad: 'LURDLLUU',
    unlock: 'Complete all exploration challenges',
    confirmed: true,
  ),
  Cheat(
    name: "'65 Vapid Dominator",
    dpad: 'LURDLRLR',
    unlock: 'Complete all fitness challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Progen Emerus',
    dpad: 'LURDLRUR',
    unlock: 'Complete all vehicle challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Inflatable Flamingo',
    dpad: 'LURDLDUD',
    unlock: 'Destroy 50 cocaine flamingos',
    confirmed: true,
  ),
  Cheat(
    name: 'MTL Pumper',
    dpad: 'LURDLRRU',
    unlock: 'Discover it in the Progress menu',
    confirmed: true,
  ),
  Cheat(
    name: 'Vapid Stanier G2 Taxi',
    dpad: 'LURDLRRL',
    unlock: 'Complete 5 sports challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Hauners P-996 Lazer',
    dpad: 'LURDLUUD',
    unlock: 'Complete all challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'HVY Bulldozer',
    dpad: 'LURDLRRD',
    unlock: 'Discover it in the Progress menu',
    confirmed: true,
  ),
  Cheat(
    name: 'Lapwing Mallard',
    dpad: 'LURDLUUU',
    unlock: 'Complete 5 vehicle challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Brimstone Golfer',
    dpad: 'LURDLRUD',
    unlock: 'Complete all sports challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Hauners Rhino Tank',
    dpad: 'LURDLRLU',
    unlock: 'Complete all survival challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Maibatsu Sanchez',
    dpad: 'LURDLLRU',
    unlock: 'Complete 5 criminal challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Nagasaki Sea Sparrow',
    dpad: 'LURDLUUR',
    unlock: 'Complete 5 exploration challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Speeder 700 GT',
    dpad: 'LURDLDUU',
    unlock: 'Complete 5 combat challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Truffade Thrax',
    dpad: 'LURDLRUU',
    unlock: 'Complete all shopping challenges',
    confirmed: true,
  ),
  Cheat(
    name: 'Western Zombie Bobber',
    dpad: 'LURDLLUD',
    unlock: 'Complete all criminal challenges',
    confirmed: true,
  ),
  // Screen filters
  Cheat(
    name: 'Golden Hour',
    dpad: 'DDURRULLUU',
    unlock: 'Spend 4 hours holding hands',
    confirmed: true,
  ),
  Cheat(
    name: 'Powdered Sugar',
    dpad: 'DDURRULLUR',
    unlock: 'Scan all space debris with WAiNK',
    confirmed: true,
  ),
  Cheat(
    name: 'Pinhole',
    dpad: 'DDURRULLUD',
    unlock: 'Clear 25 gang operations with your partner',
    confirmed: true,
  ),
  Cheat(
    name: 'Neon Jungle',
    dpad: 'DDURRULLUL',
    unlock: 'Discover all 16 Girlypop Vehicles',
    confirmed: true,
  ),
  Cheat(
    name: 'Yesteryear',
    dpad: 'DDURRULLRU',
    unlock: 'Discover the Ridgway',
    confirmed: true,
  ),
  Cheat(
    name: 'Cataclysm',
    dpad: 'DDURRULLRR',
    unlock: "Discover Martha's Vamos in the Progress menu",
    confirmed: true,
  ),
  Cheat(
    name: 'Videotape',
    dpad: 'DDURRULLRD',
    unlock: 'Complete 50 activities with your partner',
    confirmed: true,
  ),
  Cheat(
    name: 'Dark Mirror',
    dpad: 'DDURRULLRL',
    unlock: r'Make $500,000 selling vehicles',
    confirmed: true,
  ),
  Cheat(
    name: 'Migraine',
    dpad: 'DDURRULLDU',
    unlock: 'Survive 6 minutes with a 6-star Wanted Level',
    confirmed: true,
  ),
  Cheat(
    name: 'Dollhouse',
    dpad: 'DDURRULLDR',
    unlock: 'Spend 8 hours with your partner',
    confirmed: true,
  ),
  Cheat(
    name: 'Bubblegum',
    dpad: 'DDURRULLDD',
    unlock: 'Find all 24 Vice City Flamingos collectible cards',
    confirmed: true,
  ),
  Cheat(
    name: 'Fast Forward',
    dpad: 'DDURRULLDL',
    unlock: 'Complete 50 meditations',
    confirmed: true,
  ),
  Cheat(
    name: 'Fisheye',
    dpad: 'DDURRULLLU',
    unlock: 'Catch 100 fish',
    confirmed: true,
  ),
  Cheat(
    name: 'Faded Glory (screen filter)',
    dpad: 'DDURRULLLR',
    unlock: 'Rob 50 stores with your partner',
    confirmed: true,
  ),
  Cheat(
    name: 'Pixel Art',
    dpad: 'DDURRULLLD',
    unlock: r'Make $250,000 selling collectibles',
    confirmed: true,
  ),
  Cheat(
    name: 'Hellscape',
    dpad: 'DDURRULLLL',
    unlock: 'Steal 100 cop vehicles',
    confirmed: true,
  ),
];
