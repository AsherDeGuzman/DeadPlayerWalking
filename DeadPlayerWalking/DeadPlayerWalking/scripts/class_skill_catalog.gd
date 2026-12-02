extends RefCounted
class_name ClassSkillCatalog

const CLASS_ORDER: Array[String] = ["swordsman", "marksman", "tank", "mage"]

const GACHA_SINGLE_COST := 5
const GACHA_MULTI_COUNT := 10
const GACHA_MULTI_COST := 50
const EQUIP_SLOT_COUNT := 3
const SKILL_MAX_LEVEL := 5
const SKILL_SHARD_COSTS: Array[int] = [1, 2, 3, 5]
const SKILL_HEAL_FRAC_PER_LEVEL := 0.03

const RARITY_ORDER: Array[String] = ["common", "rare", "epic", "legendary"]
const RARITY_WEIGHTS := {
	"common": 75,
	"rare": 18,
	"epic": 6,
	"legendary": 1,
}
const RARITY_DUPLICATE_SHARDS := {
	"common": 1,
	"rare": 1,
	"epic": 2,
	"legendary": 3,
}
const RARITY_LABELS := {
	"common": "COMMON",
	"rare": "RARE",
	"epic": "EPIC",
	"legendary": "LEGENDARY",
}
const RARITY_COLORS := {
	"common": Color("9ab0c8"),
	"rare": Color("4cb8ff"),
	"epic": Color("c864ff"),
	"legendary": Color("ffd048"),
}
const RARITY_FRAME_PATHS := {
	"common": "res://ASSETS/UI ASSETS/Gacha/frame_common.png",
	"rare": "res://ASSETS/UI ASSETS/Gacha/frame_rare.png",
	"epic": "res://ASSETS/UI ASSETS/Gacha/frame_epic.png",
	"legendary": "res://ASSETS/UI ASSETS/Gacha/frame_legendary.png",
}
const GACHA_BANNER_PATH := "res://ASSETS/UI ASSETS/Gacha/gacha_banner.png"
const GACHA_SUMMON_VFX_PATH := "res://ASSETS/UI ASSETS/Gacha/gacha_summon_vfx.png"
const SHARD_ICON_PATH := "res://ASSETS/UI ASSETS/Gacha/shard_icon.png"

const CLASS_DEFINITIONS := {
	"swordsman": {
		"id": "swordsman",
		"name": "SWORDSMAN",
		"title": "BLADE DUELIST",
		"description": "Balanced melee striker with extended sword reach that outranges melee monsters.",
		"weapon_name": "DUNGEON EDGE",
		"weapon_id": &"swordsman_blade",
		"is_ranged": false,
		"attack_speed": 1.85,
		"attack_cooldown": 0.54,
		"attack_windup": 0.09,
		"attack_recovery": 0.12,
		"attack_range": 134.0,
		"base_health": 75,
		"base_damage": 8,
		"base_speed": 200.0,
		"damage_reduction": 0.10,
		"resource_id": "stamina",
		"resource_name": "STAMINA",
		"resource_short": "STA",
		"resource_max": 100.0,
		"resource_regen_per_sec": 2.6,
		"resource_on_basic_attack": 3.0,
		"resource_on_basic_hit": 2.0,
		"resource_color": Color("ff9e38"),
		"resource_glow": Color("ffe29a"),
		"resource_track": Color("2a1a10"),
		"resource_upgrade_icon_path": "res://ASSETS/UI ASSETS/Upgrades/Upgrade Icon — Stamina Regen.png",
		"accent": Color("ff4460"),
		"secondary": Color("ffd690"),
		"emblem_path": "res://ASSETS/UI ASSETS/Classes/swordsman.png",
		"chibi_icon_path": "res://ASSETS/UI ASSETS/Classes/chibi_swordsman.png",
	},
	"marksman": {
		"id": "marksman",
		"name": "MARKSMAN",
		"title": "DUSK RANGER",
		"description": "High-mobility ranged hunter firing rapid piercing bolts from safety.",
		"weapon_name": "WARDEN CROSSBOW",
		"weapon_id": &"marksman_bow",
		"is_ranged": true,
		"attack_speed": 2.25,
		"attack_cooldown": 0.44,
		"attack_windup": 0.06,
		"attack_recovery": 0.09,
		"attack_range": 420.0,
		"base_health": 60,
		"base_damage": 7,
		"base_speed": 212.0,
		"damage_reduction": 0.05,
		"resource_id": "ammo_energy",
		"resource_name": "AMMO ENERGY",
		"resource_short": "AMO",
		"resource_max": 100.0,
		"resource_regen_per_sec": 2.4,
		"resource_on_basic_attack": 2.4,
		"resource_on_basic_hit": 1.6,
		"resource_color": Color("38e8b0"),
		"resource_glow": Color("b8fff0"),
		"resource_track": Color("0d2620"),
		"resource_upgrade_icon_path": "res://ASSETS/UI ASSETS/Upgrades/Upgrade Icon — Ammo Energy Regen.png",
		"accent": Color("3ce8ad"),
		"secondary": Color("d0fff0"),
		"emblem_path": "res://ASSETS/UI ASSETS/Classes/marksman.png",
		"chibi_icon_path": "res://ASSETS/UI ASSETS/Classes/chibi_marksman.png",
	},
	"tank": {
		"id": "tank",
		"name": "TANK",
		"title": "IRON VANGUARD",
		"description": "Armored juggernaut wielding Bastion Sword & Tower Shield with 28% damage reduction and active Shield Block (Right-Click / F) — can basic attack while blocking.",
		"weapon_name": "BASTION SWORD & SHIELD",
		"weapon_id": &"tank_bulwark",
		"is_ranged": false,
		"attack_speed": 1.32,
		"attack_cooldown": 0.76,
		"attack_windup": 0.16,
		"attack_recovery": 0.18,
		"attack_range": 122.0,
		"base_health": 120,
		"base_damage": 9,
		"base_speed": 176.0,
		"damage_reduction": 0.28,
		"resource_id": "vigor",
		"resource_name": "VIGOR",
		"resource_short": "VIG",
		"resource_max": 100.0,
		"resource_regen_per_sec": 2.2,
		"resource_on_basic_attack": 4.2,
		"resource_on_basic_hit": 2.6,
		"resource_color": Color("f5c542"),
		"resource_glow": Color("fff4b8"),
		"resource_track": Color("261e0c"),
		"resource_upgrade_icon_path": "res://ASSETS/UI ASSETS/Upgrades/Upgrade Icon — Vigor Regen.png",
		"accent": Color("f0b844"),
		"secondary": Color("fff2ba"),
		"emblem_path": "res://ASSETS/UI ASSETS/Classes/tank.png",
		"chibi_icon_path": "res://ASSETS/UI ASSETS/Classes/chibi_tank.png",
	},
	"mage": {
		"id": "mage",
		"name": "MAGE",
		"title": "ARCANE WEAVER",
		"description": "High-burst spellcaster channeling an Arcane Staff for bolts, elemental novas, and meteors.",
		"weapon_name": "ARCANE STAFF",
		"weapon_id": &"mage_focus",
		"is_ranged": true,
		"attack_speed": 1.45,
		"attack_cooldown": 0.68,
		"attack_windup": 0.14,
		"attack_recovery": 0.16,
		"attack_range": 380.0,
		"base_health": 55,
		"base_damage": 9,
		"base_speed": 192.0,
		"damage_reduction": 0.08,
		"resource_id": "mana",
		"resource_name": "MANA",
		"resource_short": "MP",
		"resource_max": 120.0,
		"resource_regen_per_sec": 3.2,
		"resource_on_basic_attack": 3.4,
		"resource_on_basic_hit": 2.2,
		"resource_color": Color("4aa8ff"),
		"resource_glow": Color("a8e4ff"),
		"resource_track": Color("0e1a2e"),
		"resource_upgrade_icon_path": "res://ASSETS/UI ASSETS/Upgrades/Upgrade Icon — Mana Regen.png",
		"accent": Color("a860ff"),
		"secondary": Color("74e8ff"),
		"emblem_path": "res://ASSETS/UI ASSETS/Classes/mage.png",
		"chibi_icon_path": "res://ASSETS/UI ASSETS/Classes/chibi_mage.png",
	},
}

const SKILLS := {
	# ==================== SWORDSMAN (12) ====================
	"sw_rending_dash": {
		"id": "sw_rending_dash", "name": "RENDING DASH", "class_id": "swordsman", "rarity": "common",
		"shape": "dash_slash", "cooldown": 3.4, "damage_mult": 1.45, "radius": 110.0, "stun": 0.0, "count": 1,
		"resource_cost": 20.0, "foreswing": 0.14, "backswing": 0.22,
		"color": Color("ff3a58"), "secondary": Color("ffb480"),
		"description": "Surge forward in a crimson blur, slicing all foes along your path.",
	},
	"sw_crescent_arc": {
		"id": "sw_crescent_arc", "name": "CRESCENT ARC", "class_id": "swordsman", "rarity": "common",
		"shape": "cleave_arc", "cooldown": 3.8, "damage_mult": 1.55, "radius": 148.0, "stun": 0.0, "count": 1,
		"resource_cost": 22.0, "foreswing": 0.18, "backswing": 0.24,
		"color": Color("ff6454"), "secondary": Color("ffe0a8"),
		"description": "Unleash a wide crescent blade wave cleaving enemies ahead.",
	},
	"sw_pommel_strike": {
		"id": "sw_pommel_strike", "name": "POMMEL STRIKE", "class_id": "swordsman", "rarity": "common",
		"shape": "slam_stun", "cooldown": 5.0, "damage_mult": 1.40, "radius": 122.0, "stun": 0.85, "count": 1,
		"resource_cost": 24.0, "foreswing": 0.22, "backswing": 0.26,
		"color": Color("e8a454"), "secondary": Color("fff0c4"),
		"description": "Concussive heavy blow that stuns nearby enemies for 0.85s.",
	},
	"sw_blade_flurry": {
		"id": "sw_blade_flurry", "name": "BLADE FLURRY", "class_id": "swordsman", "rarity": "common",
		"shape": "cone_blast", "cooldown": 4.6, "damage_mult": 1.65, "radius": 175.0, "stun": 0.0, "count": 3,
		"resource_cost": 25.0, "foreswing": 0.18, "backswing": 0.26,
		"color": Color("ff5272"), "secondary": Color("ffd6dc"),
		"description": "Rapid directional flurry shredding every enemy in a front cone.",
	},
	"sw_spinning_blade": {
		"id": "sw_spinning_blade", "name": "SPINNING BLADE", "class_id": "swordsman", "rarity": "rare",
		"shape": "spin_aoe", "cooldown": 6.5, "damage_mult": 1.75, "radius": 195.0, "stun": 0.0, "count": 1,
		"resource_cost": 32.0, "foreswing": 0.22, "backswing": 0.28,
		"color": Color("ff3850"), "secondary": Color("ff90a4"),
		"description": "360-degree crimson whirlwind slashing and knocking back surrounding foes.",
	},
	"sw_crimson_wave": {
		"id": "sw_crimson_wave", "name": "CRIMSON WAVE", "class_id": "swordsman", "rarity": "rare",
		"shape": "projectile_pierce", "cooldown": 5.8, "damage_mult": 1.85, "radius": 90.0, "stun": 0.0, "count": 1,
		"resource_cost": 30.0, "foreswing": 0.20, "backswing": 0.24,
		"color": Color("e82448"), "secondary": Color("ff8c70"),
		"description": "Project a piercing blood-steel slash wave through all enemies in line.",
	},
	"sw_iron_parry": {
		"id": "sw_iron_parry", "name": "IRON RIPOSTE", "class_id": "swordsman", "rarity": "rare",
		"shape": "shield_buff", "cooldown": 7.5, "damage_mult": 1.35, "radius": 150.0, "stun": 0.4, "shield_frac": 0.30,
		"resource_cost": 30.0, "foreswing": 0.16, "backswing": 0.24,
		"color": Color("c8d8e8"), "secondary": Color("ff6c7c"),
		"description": "Gain a 30% max HP guard barrier and unleash a counter-slash burst.",
	},
	"sw_ground_impact": {
		"id": "sw_ground_impact", "name": "GROUND IMPACT", "class_id": "swordsman", "rarity": "rare",
		"shape": "slam_stun", "cooldown": 8.2, "damage_mult": 2.05, "radius": 185.0, "stun": 1.15, "count": 1,
		"resource_cost": 35.0, "foreswing": 0.26, "backswing": 0.30,
		"color": Color("ff6a2c"), "secondary": Color("ffe088"),
		"description": "Shatter the dungeon floor in a shockwave that stuns enemies for 1.15s.",
	},
	"sw_phantom_step": {
		"id": "sw_phantom_step", "name": "PHANTOM STEP", "class_id": "swordsman", "rarity": "epic",
		"shape": "blink_strike", "cooldown": 7.2, "damage_mult": 2.20, "radius": 155.0, "stun": 0.35, "count": 1,
		"resource_cost": 40.0, "foreswing": 0.16, "backswing": 0.24,
		"color": Color("d83888"), "secondary": Color("ff9ad0"),
		"description": "Blink directly onto your target with a devastating cross-slash.",
	},
	"sw_blood_tempest": {
		"id": "sw_blood_tempest", "name": "BLOOD TEMPEST", "class_id": "swordsman", "rarity": "epic",
		"shape": "nova_ring", "cooldown": 9.0, "damage_mult": 2.15, "radius": 225.0, "stun": 0.0, "heal_frac": 0.25,
		"resource_cost": 45.0, "foreswing": 0.26, "backswing": 0.30,
		"color": Color("cc1838"), "secondary": Color("ff6884"),
		"description": "Erupt in a twin-ring crimson blade storm that heals for 25% of damage dealt.",
	},
	"sw_executioner_edge": {
		"id": "sw_executioner_edge", "name": "EXECUTIONER'S EDGE", "class_id": "swordsman", "rarity": "epic",
		"shape": "cleave_arc", "cooldown": 8.5, "damage_mult": 2.55, "radius": 180.0, "stun": 0.5, "count": 1,
		"resource_cost": 42.0, "foreswing": 0.28, "backswing": 0.32,
		"color": Color("ff2844"), "secondary": Color("ffd278"),
		"description": "Colossal guillotine cleave dealing immense damage in front of you.",
	},
	"sw_heaven_splitter": {
		"id": "sw_heaven_splitter", "name": "HEAVEN SPLITTER", "class_id": "swordsman", "rarity": "legendary",
		"shape": "meteor_aoe", "cooldown": 11.0, "damage_mult": 2.95, "radius": 210.0, "stun": 1.0, "count": 3,
		"resource_cost": 55.0, "foreswing": 0.32, "backswing": 0.34,
		"color": Color("ffaa24"), "secondary": Color("fff2b0"),
		"description": "Call down three golden skyblades that devastate and stun the arena.",
	},

	# ==================== MARKSMAN (12) ====================
	"mk_phantom_vault": {
		"id": "mk_phantom_vault", "name": "PHANTOM VAULT", "class_id": "marksman", "rarity": "common",
		"shape": "dash_back_volley", "cooldown": 3.6, "damage_mult": 0.72, "radius": 100.0, "stun": 0.0, "count": 3,
		"resource_cost": 20.0, "foreswing": 0.12, "backswing": 0.20,
		"color": Color("3cf0b4"), "secondary": Color("c8ffe8"),
		"description": "Vault backwards with brief invulnerability while loosing 3 bolts.",
	},
	"mk_piercing_bolt": {
		"id": "mk_piercing_bolt", "name": "PIERCING BOLT", "class_id": "marksman", "rarity": "common",
		"shape": "projectile_pierce", "cooldown": 4.2, "damage_mult": 1.60, "radius": 80.0, "stun": 0.0, "count": 1,
		"resource_cost": 22.0, "foreswing": 0.16, "backswing": 0.20,
		"color": Color("48d8ff"), "secondary": Color("d4f6ff"),
		"description": "Fire a high-velocity hardened bolt that pierces every foe in its path.",
	},
	"mk_quick_volley": {
		"id": "mk_quick_volley", "name": "QUICK VOLLEY", "class_id": "marksman", "rarity": "common",
		"shape": "projectile_volley", "cooldown": 5.5, "damage_mult": 0.55, "radius": 90.0, "stun": 0.0, "count": 5,
		"resource_cost": 24.0, "foreswing": 0.16, "backswing": 0.22,
		"color": Color("58e898"), "secondary": Color("d8ffe4"),
		"description": "Fan out five emerald bolts across a wide forward spread.",
	},
	"mk_caltrop_trap": {
		"id": "mk_caltrop_trap", "name": "CALTROP BURST", "class_id": "marksman", "rarity": "common",
		"shape": "slam_stun", "cooldown": 6.0, "damage_mult": 1.30, "radius": 150.0, "stun": 0.95, "count": 1,
		"resource_cost": 22.0, "foreswing": 0.18, "backswing": 0.22,
		"color": Color("b8c474"), "secondary": Color("f0f4b8"),
		"description": "Detonate iron caltrops at your feet, damaging and stunning pursuers.",
	},
	"mk_shadow_shot": {
		"id": "mk_shadow_shot", "name": "SHADOW SHOT", "class_id": "marksman", "rarity": "rare",
		"shape": "projectile_pierce", "cooldown": 8.0, "damage_mult": 2.35, "radius": 100.0, "stun": 0.3, "count": 1,
		"resource_cost": 32.0, "foreswing": 0.24, "backswing": 0.26,
		"color": Color("9048ff"), "secondary": Color("58f0e0"),
		"description": "Channel a void-piercing rail bolt with devastating line penetration.",
	},
	"mk_frost_arrow": {
		"id": "mk_frost_arrow", "name": "FROSTBITE ARROW", "class_id": "marksman", "rarity": "rare",
		"shape": "meteor_aoe", "cooldown": 6.4, "damage_mult": 1.75, "radius": 165.0, "stun": 0.85, "count": 1,
		"resource_cost": 30.0, "foreswing": 0.20, "backswing": 0.24,
		"color": Color("54d4ff"), "secondary": Color("e4faff"),
		"description": "Loose a cryo-tipped arrow that shatters into a freezing blast zone.",
	},
	"mk_ricochet_shot": {
		"id": "mk_ricochet_shot", "name": "RICOCHET BOLT", "class_id": "marksman", "rarity": "rare",
		"shape": "chain_arc", "cooldown": 6.2, "damage_mult": 1.70, "radius": 340.0, "stun": 0.0, "count": 4,
		"resource_cost": 30.0, "foreswing": 0.18, "backswing": 0.24,
		"color": Color("f0d848"), "secondary": Color("72f0ff"),
		"description": "Fire a charged bolt that ricochets rapidly across up to 4 targets.",
	},
	"mk_hawks_eye": {
		"id": "mk_hawks_eye", "name": "HAWK'S EYE", "class_id": "marksman", "rarity": "rare",
		"shape": "warcry_buff", "cooldown": 8.5, "damage_mult": 1.0, "radius": 120.0, "buff_duration": 5.0,
		"resource_cost": 28.0, "foreswing": 0.16, "backswing": 0.20,
		"color": Color("70ff9c"), "secondary": Color("fff098"),
		"description": "Sharpen focus for 5s: +35% attack damage and +25% movement speed.",
	},
	"mk_arrow_rain": {
		"id": "mk_arrow_rain", "name": "ARROW RAIN", "class_id": "marksman", "rarity": "epic",
		"shape": "meteor_aoe", "cooldown": 8.8, "damage_mult": 2.30, "radius": 195.0, "stun": 0.0, "count": 3,
		"resource_cost": 42.0, "foreswing": 0.26, "backswing": 0.28,
		"color": Color("38e0a8"), "secondary": Color("b8ffea"),
		"description": "Blanket the target zone in three cascading waves of skyward arrows.",
	},
	"mk_venom_salvo": {
		"id": "mk_venom_salvo", "name": "VENOM SALVO", "class_id": "marksman", "rarity": "epic",
		"shape": "projectile_volley", "cooldown": 7.6, "damage_mult": 0.62, "radius": 100.0, "stun": 0.0, "count": 7,
		"resource_cost": 40.0, "foreswing": 0.20, "backswing": 0.26,
		"color": Color("78e830"), "secondary": Color("d8ff88"),
		"description": "Unleash seven corrosive toxic bolts blanketing the entire front arc.",
	},
	"mk_ghost_snipe": {
		"id": "mk_ghost_snipe", "name": "GHOST SNIPE", "class_id": "marksman", "rarity": "epic",
		"shape": "blink_strike", "cooldown": 8.0, "damage_mult": 2.40, "radius": 165.0, "stun": 0.45, "count": 2,
		"resource_cost": 42.0, "foreswing": 0.16, "backswing": 0.24,
		"color": Color("a864ff"), "secondary": Color("88ffe8"),
		"description": "Phase-step instantly and strike targets with twin spectral blasts.",
	},
	"mk_starfall_barrage": {
		"id": "mk_starfall_barrage", "name": "STARFALL BARRAGE", "class_id": "marksman", "rarity": "legendary",
		"shape": "nova_ring", "cooldown": 11.0, "damage_mult": 2.85, "radius": 240.0, "stun": 0.5, "count": 12,
		"resource_cost": 55.0, "foreswing": 0.28, "backswing": 0.32,
		"color": Color("ffd848"), "secondary": Color("72fff0"),
		"description": "Fire a 12-bolt radiant starfall nova piercing enemies in all directions.",
	},

	# ==================== TANK (12) ====================
	"tk_shield_bash": {
		"id": "tk_shield_bash", "name": "SHIELD BASH", "class_id": "tank", "rarity": "common",
		"shape": "slam_stun", "cooldown": 4.0, "damage_mult": 1.45, "radius": 140.0, "stun": 0.95, "count": 1,
		"resource_cost": 22.0, "foreswing": 0.22, "backswing": 0.26,
		"color": Color("e8a838"), "secondary": Color("fff0b0"),
		"description": "Crush foes ahead with your shield, stunning them for 0.95s.",
	},
	"tk_iron_bulwark": {
		"id": "tk_iron_bulwark", "name": "IRON BULWARK", "class_id": "tank", "rarity": "common",
		"shape": "shield_buff", "cooldown": 6.5, "damage_mult": 1.15, "radius": 145.0, "stun": 0.0, "shield_frac": 0.40,
		"resource_cost": 25.0, "foreswing": 0.20, "backswing": 0.26,
		"color": Color("d8b058"), "secondary": Color("fff4cc"),
		"description": "Forge a golden barrier absorbing 40% of your max HP in damage.",
	},
	"tk_bull_charge": {
		"id": "tk_bull_charge", "name": "BULL CHARGE", "class_id": "tank", "rarity": "common",
		"shape": "dash_slash", "cooldown": 5.0, "damage_mult": 1.60, "radius": 125.0, "stun": 0.55, "count": 1,
		"resource_cost": 24.0, "foreswing": 0.18, "backswing": 0.26,
		"color": Color("ff8830"), "secondary": Color("ffdca0"),
		"description": "Ram forward in heavy plate, smashing and stunning foes on impact.",
	},
	"tk_sweep_cleave": {
		"id": "tk_sweep_cleave", "name": "BASTION CLEAVE", "class_id": "tank", "rarity": "common",
		"shape": "cleave_arc", "cooldown": 4.6, "damage_mult": 1.55, "radius": 165.0, "stun": 0.0, "count": 1,
		"resource_cost": 22.0, "foreswing": 0.24, "backswing": 0.28,
		"color": Color("c89850"), "secondary": Color("f8e4b0"),
		"description": "Swing your heavy cleaver in a sweeping arc throwing foes back.",
	},
	"tk_quake_stomp": {
		"id": "tk_quake_stomp", "name": "QUAKE STOMP", "class_id": "tank", "rarity": "rare",
		"shape": "spin_aoe", "cooldown": 6.8, "damage_mult": 1.80, "radius": 205.0, "stun": 1.10, "count": 1,
		"resource_cost": 32.0, "foreswing": 0.28, "backswing": 0.30,
		"color": Color("e87828"), "secondary": Color("ffd478"),
		"description": "Stomp the stone floor to erupt a seismic shockwave stunning all foes.",
	},
	"tk_gravity_pull": {
		"id": "tk_gravity_pull", "name": "CHAIN VORTEX", "class_id": "tank", "rarity": "rare",
		"shape": "pull_vortex", "cooldown": 7.0, "damage_mult": 1.65, "radius": 245.0, "stun": 0.65, "count": 1,
		"resource_cost": 32.0, "foreswing": 0.26, "backswing": 0.30,
		"color": Color("c85838"), "secondary": Color("ffb078"),
		"description": "Yank surrounding enemies inward with iron chains and crush them.",
	},
	"tk_fortify_roar": {
		"id": "tk_fortify_roar", "name": "WARLORD ROAR", "class_id": "tank", "rarity": "rare",
		"shape": "heal_aura", "cooldown": 9.0, "damage_mult": 1.25, "radius": 180.0, "heal_frac": 0.40, "buff_duration": 4.5,
		"resource_cost": 35.0, "foreswing": 0.24, "backswing": 0.28,
		"color": Color("f0c048"), "secondary": Color("b8ff98"),
		"description": "Bellow a fortress warcry healing for 40% of damage dealt and boosting damage.",
	},
	"tk_anvil_throw": {
		"id": "tk_anvil_throw", "name": "ANVIL TOSS", "class_id": "tank", "rarity": "rare",
		"shape": "projectile_pierce", "cooldown": 6.2, "damage_mult": 1.90, "radius": 95.0, "stun": 0.75, "count": 1,
		"resource_cost": 30.0, "foreswing": 0.26, "backswing": 0.28,
		"color": Color("b8c4d4"), "secondary": Color("ffc868"),
		"description": "Hurl a forged iron anvil that plows through and stuns enemies.",
	},
	"tk_aegis_nova": {
		"id": "tk_aegis_nova", "name": "AEGIS NOVA", "class_id": "tank", "rarity": "epic",
		"shape": "nova_ring", "cooldown": 8.2, "damage_mult": 2.20, "radius": 225.0, "stun": 0.7, "shield_frac": 0.25,
		"resource_cost": 42.0, "foreswing": 0.30, "backswing": 0.34,
		"color": Color("ffd048"), "secondary": Color("fff8cc"),
		"description": "Detonate your shield in a radiant nova while refreshing a 25% barrier.",
	},
	"tk_titan_leap": {
		"id": "tk_titan_leap", "name": "TITAN LEAP", "class_id": "tank", "rarity": "epic",
		"shape": "blink_strike", "cooldown": 8.0, "damage_mult": 2.35, "radius": 190.0, "stun": 1.20, "count": 1,
		"resource_cost": 42.0, "foreswing": 0.24, "backswing": 0.32,
		"color": Color("ff6828"), "secondary": Color("ffe088"),
		"description": "Vault directly onto your target, slamming down with a 1.2s stun crater.",
	},
	"tk_juggernaut_spin": {
		"id": "tk_juggernaut_spin", "name": "JUGGERNAUT CYCLONE", "class_id": "tank", "rarity": "epic",
		"shape": "spin_aoe", "cooldown": 8.6, "damage_mult": 2.30, "radius": 220.0, "stun": 0.4, "count": 1,
		"resource_cost": 44.0, "foreswing": 0.28, "backswing": 0.34,
		"color": Color("ff9c30"), "secondary": Color("ffe8a0"),
		"description": "Spin relentlessly in iron fury, battering every surrounding enemy.",
	},
	"tk_citadel_judgment": {
		"id": "tk_citadel_judgment", "name": "CITADEL JUDGMENT", "class_id": "tank", "rarity": "legendary",
		"shape": "meteor_aoe", "cooldown": 11.5, "damage_mult": 2.90, "radius": 220.0, "stun": 1.3, "count": 3, "shield_frac": 0.45,
		"resource_cost": 55.0, "foreswing": 0.36, "backswing": 0.38,
		"color": Color("ffe054"), "secondary": Color("ffffff"),
		"description": "Summon three golden fortress pillars and gain a towering 45% shield.",
	},

	# ==================== MAGE (12) ====================
	"mg_arcane_bolt": {
		"id": "mg_arcane_bolt", "name": "ARCANE LANCE", "class_id": "mage", "rarity": "common",
		"shape": "projectile_pierce", "cooldown": 3.4, "damage_mult": 1.55, "radius": 80.0, "stun": 0.0, "count": 1,
		"resource_cost": 22.0, "foreswing": 0.18, "backswing": 0.22,
		"color": Color("a858ff"), "secondary": Color("e4c8ff"),
		"description": "Fire a razor-sharp amethyst lance piercing straight through foes.",
	},
	"mg_frost_nova": {
		"id": "mg_frost_nova", "name": "FROST NOVA", "class_id": "mage", "rarity": "common",
		"shape": "spin_aoe", "cooldown": 5.2, "damage_mult": 1.50, "radius": 190.0, "stun": 1.05, "count": 1,
		"resource_cost": 26.0, "foreswing": 0.22, "backswing": 0.26,
		"color": Color("48d0ff"), "secondary": Color("e0f8ff"),
		"description": "Unleash a freezing crystal ring that chills and stuns all nearby foes.",
	},
	"mg_fireball": {
		"id": "mg_fireball", "name": "CINDER ORB", "class_id": "mage", "rarity": "common",
		"shape": "meteor_aoe", "cooldown": 4.8, "damage_mult": 1.75, "radius": 165.0, "stun": 0.0, "count": 1,
		"resource_cost": 28.0, "foreswing": 0.24, "backswing": 0.26,
		"color": Color("ff5824"), "secondary": Color("ffe078"),
		"description": "Detonate a blazing cinder sphere on your target in a fiery blast.",
	},
	"mg_phase_blink": {
		"id": "mg_phase_blink", "name": "PHASE BLINK", "class_id": "mage", "rarity": "common",
		"shape": "blink_strike", "cooldown": 4.5, "damage_mult": 1.40, "radius": 145.0, "stun": 0.0, "count": 1,
		"resource_cost": 24.0, "foreswing": 0.14, "backswing": 0.22,
		"color": Color("8860ff"), "secondary": Color("78f0ff"),
		"description": "Teleport instantaneously through space, erupting with arcane force.",
	},
	"mg_chain_lightning": {
		"id": "mg_chain_lightning", "name": "CHAIN LIGHTNING", "class_id": "mage", "rarity": "rare",
		"shape": "chain_arc", "cooldown": 5.8, "damage_mult": 1.85, "radius": 360.0, "stun": 0.35, "count": 5,
		"resource_cost": 36.0, "foreswing": 0.24, "backswing": 0.26,
		"color": Color("48d8ff"), "secondary": Color("fff498"),
		"description": "Arc high-voltage lightning jumping across up to 5 enemies in the room.",
	},
	"mg_mana_barrier": {
		"id": "mg_mana_barrier", "name": "MANA AEGIS", "class_id": "mage", "rarity": "rare",
		"shape": "shield_buff", "cooldown": 7.2, "damage_mult": 1.35, "radius": 165.0, "stun": 0.3, "shield_frac": 0.35,
		"resource_cost": 34.0, "foreswing": 0.18, "backswing": 0.24,
		"color": Color("6498ff"), "secondary": Color("d0f0ff"),
		"description": "Raise a 35% crystalline barrier that knocks back nearby attackers.",
	},
	"mg_void_vortex": {
		"id": "mg_void_vortex", "name": "VOID SINGULARITY", "class_id": "mage", "rarity": "rare",
		"shape": "pull_vortex", "cooldown": 7.4, "damage_mult": 1.90, "radius": 245.0, "stun": 0.75, "count": 1,
		"resource_cost": 38.0, "foreswing": 0.26, "backswing": 0.28,
		"color": Color("9028e8"), "secondary": Color("ff78d8"),
		"description": "Open a gravity rift dragging enemies together before imploding.",
	},
	"mg_prism_fan": {
		"id": "mg_prism_fan", "name": "PRISMATIC FAN", "class_id": "mage", "rarity": "rare",
		"shape": "projectile_volley", "cooldown": 5.6, "damage_mult": 0.58, "radius": 90.0, "stun": 0.0, "count": 6,
		"resource_cost": 34.0, "foreswing": 0.20, "backswing": 0.24,
		"color": Color("d068ff"), "secondary": Color("78f8ff"),
		"description": "Cast six crystalline arcane shards fanning across the battlefield.",
	},
	"mg_meteor_shower": {
		"id": "mg_meteor_shower", "name": "METEOR SHOWER", "class_id": "mage", "rarity": "epic",
		"shape": "meteor_aoe", "cooldown": 8.8, "damage_mult": 2.40, "radius": 200.0, "stun": 0.5, "count": 3,
		"resource_cost": 48.0, "foreswing": 0.30, "backswing": 0.32,
		"color": Color("ff3c28"), "secondary": Color("ffd068"),
		"description": "Call three blazing meteors crashing down around your target.",
	},
	"mg_glacial_spire": {
		"id": "mg_glacial_spire", "name": "GLACIAL SPIRE", "class_id": "mage", "rarity": "epic",
		"shape": "cone_blast", "cooldown": 7.8, "damage_mult": 2.25, "radius": 220.0, "stun": 1.20, "count": 1,
		"resource_cost": 46.0, "foreswing": 0.26, "backswing": 0.30,
		"color": Color("30b8ff"), "secondary": Color("d8f8ff"),
		"description": "Erupt jagged ice spires in a deep-freeze cone stunning foes for 1.2s.",
	},
	"mg_soul_siphon": {
		"id": "mg_soul_siphon", "name": "SOUL SIPHON", "class_id": "mage", "rarity": "epic",
		"shape": "heal_aura", "cooldown": 8.5, "damage_mult": 1.95, "radius": 225.0, "heal_frac": 0.35,
		"resource_cost": 48.0, "foreswing": 0.26, "backswing": 0.30,
		"color": Color("c838a8"), "secondary": Color("78ffc8"),
		"description": "Drain life essence from surrounding enemies, healing for 35% of damage dealt.",
	},
	"mg_astral_cataclysm": {
		"id": "mg_astral_cataclysm", "name": "ASTRAL CATACLYSM", "class_id": "mage", "rarity": "legendary",
		"shape": "nova_ring", "cooldown": 11.0, "damage_mult": 3.05, "radius": 260.0, "stun": 0.85, "count": 12,
		"resource_cost": 64.0, "foreswing": 0.34, "backswing": 0.36,
		"color": Color("d868ff"), "secondary": Color("ffe878"),
		"description": "Trigger a cosmic supernova ring and 12-star arcane barrage.",
	},
}


static func is_valid_class(class_id: String) -> bool:
	return CLASS_DEFINITIONS.has(class_id)


static func normalize_class(class_id: String) -> String:
	return class_id if CLASS_DEFINITIONS.has(class_id) else "swordsman"


static func get_class_def(class_id: String) -> Dictionary:
	return CLASS_DEFINITIONS[normalize_class(class_id)] as Dictionary


static func get_class_chibi_icon_path(class_id: String) -> String:
	var cdef := get_class_def(class_id)
	return str(cdef.get("chibi_icon_path", cdef.get("emblem_path", "")))


static func get_skill_def(skill_id: String) -> Dictionary:
	if not SKILLS.has(skill_id):
		return {}
	return SKILLS[skill_id] as Dictionary


static func get_class_resource_def(class_id: String) -> Dictionary:
	var cdef := get_class_def(class_id)
	return {
		"id": str(cdef.get("resource_id", "stamina")),
		"name": str(cdef.get("resource_name", "STAMINA")),
		"short": str(cdef.get("resource_short", "STA")),
		"max": float(cdef.get("resource_max", 100.0)),
		"regen_per_sec": float(cdef.get("resource_regen_per_sec", 2.6)),
		"on_basic_attack": float(cdef.get("resource_on_basic_attack", 3.0)),
		"on_basic_hit": float(cdef.get("resource_on_basic_hit", 2.0)),
		"color": cdef.get("resource_color", Color("ff9e38")) as Color,
		"glow": cdef.get("resource_glow", Color("ffe29a")) as Color,
		"track": cdef.get("resource_track", Color("2a1a10")) as Color,
		"upgrade_icon_path": str(cdef.get("resource_upgrade_icon_path", "res://ASSETS/UI ASSETS/Upgrades/Upgrade Icon — Resource Regen.png")),
	}


static func get_skill_resource_cost(skill_id: String) -> float:
	var sdef := get_skill_def(skill_id)
	if sdef.is_empty():
		return 0.0
	return maxf(0.0, float(sdef.get("resource_cost", 25.0)))


static func get_skill_foreswing(skill_id: String) -> float:
	var sdef := get_skill_def(skill_id)
	if sdef.is_empty():
		return 0.16
	return maxf(0.04, float(sdef.get("foreswing", 0.18)))


static func get_skill_backswing(skill_id: String) -> float:
	var sdef := get_skill_def(skill_id)
	if sdef.is_empty():
		return 0.22
	return maxf(0.06, float(sdef.get("backswing", 0.24)))


static func get_skill_heal_fraction(skill_id: String, level: int = 1) -> float:
	var sdef := get_skill_def(skill_id)
	if sdef.is_empty():
		return 0.0
	var base_frac := float(sdef.get("heal_frac", 0.0))
	if base_frac <= 0.0:
		return 0.0
	return base_frac + float(maxi(1, level) - 1) * SKILL_HEAL_FRAC_PER_LEVEL


static func get_skill_icon_path(skill_id: String) -> String:
	return "res://ASSETS/SKILL ASSETS/ClassSkills/Icons/%s.png" % skill_id


static func get_skill_vfx_path(skill_id: String) -> String:
	return "res://ASSETS/SKILL ASSETS/ClassSkills/VFX/%s_vfx.png" % skill_id


static func get_skill_ids_for_class(class_id: String) -> Array[String]:
	var normalized := normalize_class(class_id)
	var out: Array[String] = []
	for sid in SKILLS.keys():
		var def: Dictionary = SKILLS[sid] as Dictionary
		if str(def.get("class_id", "")) == normalized:
			out.append(str(sid))
	return out


static func get_skills_for_class(class_id: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for sid in get_skill_ids_for_class(class_id):
		out.append(SKILLS[sid] as Dictionary)
	return out


static func get_shard_upgrade_cost(current_level: int) -> int:
	if current_level <= 0 or current_level >= SKILL_MAX_LEVEL:
		return 0
	var idx := clampi(current_level - 1, 0, SKILL_SHARD_COSTS.size() - 1)
	return int(SKILL_SHARD_COSTS[idx])


static func get_duplicate_shards(rarity: String) -> int:
	return int(RARITY_DUPLICATE_SHARDS.get(rarity, 1))


static func roll_gacha_skill_id(class_id: String, guarantee_rare_plus: bool = false) -> String:
	var normalized := normalize_class(class_id)
	var by_rarity: Dictionary = {"common": [], "rare": [], "epic": [], "legendary": []}
	for sid in get_skill_ids_for_class(normalized):
		var rar := str((SKILLS[sid] as Dictionary).get("rarity", "common"))
		if by_rarity.has(rar):
			(by_rarity[rar] as Array).append(sid)

	var rarities_pool: Array[String] = ["rare", "epic", "legendary"] if guarantee_rare_plus else RARITY_ORDER
	var total_weight := 0
	for rar in rarities_pool:
		if not (by_rarity[rar] as Array).is_empty():
			total_weight += int(RARITY_WEIGHTS.get(rar, 1))
	var roll := randi_range(1, maxi(1, total_weight))
	var chosen_rarity := rarities_pool[0]
	var acc := 0
	for rar in rarities_pool:
		if (by_rarity[rar] as Array).is_empty():
			continue
		acc += int(RARITY_WEIGHTS.get(rar, 1))
		if roll <= acc:
			chosen_rarity = rar
			break
	var candidates: Array = by_rarity[chosen_rarity] as Array
	if candidates.is_empty():
		var fallback := get_skill_ids_for_class(normalized)
		return fallback[0] if not fallback.is_empty() else "sw_rending_dash"
	return str(candidates[randi() % candidates.size()])
