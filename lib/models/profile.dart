class Skill {
  int xp;
  int level;
  int count;

  Skill({
    required this.xp,
    required this.level,
    required this.count,
  });

  factory Skill.fromJson(Map<String, dynamic> json) {
    return Skill(
      xp: json['xp'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      count: json['count'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'xp': xp,
      'level': level,
      'count': count,
    };
  }

  Skill clone() {
    return Skill(xp: xp, level: level, count: count);
  }
}

class Profile {
  int xp;
  int level;
  int prestige;
  Map<String, Skill> skills;
  int streakDays;
  String lastActiveDate;
  String name;
  String charClass;
  int gold;
  double audioVolume;
  bool isMuted;
  int activeElixirUntil; // timestamp
  bool hasShield;
  List<String> customRewards;

  Profile({
    required this.xp,
    required this.level,
    required this.prestige,
    required this.skills,
    required this.streakDays,
    required this.lastActiveDate,
    required this.name,
    required this.charClass,
    required this.gold,
    required this.audioVolume,
    required this.isMuted,
    required this.activeElixirUntil,
    required this.hasShield,
    required this.customRewards,
  });

  factory Profile.fromJson(Map<String, dynamic> json) {
    final Map<String, Skill> parsedSkills = {};
    final skillsRaw = json['skills'] as Map<String, dynamic>? ?? {};
    skillsRaw.forEach((k, v) {
      if (v is Map<String, dynamic>) {
        parsedSkills[k] = Skill.fromJson(v);
      }
    });

    // Make sure we have standard discipline, structure, focus tracks
    if (!parsedSkills.containsKey('discipline')) {
      parsedSkills['discipline'] = Skill(xp: 0, level: 1, count: 0);
    }
    if (!parsedSkills.containsKey('structure')) {
      parsedSkills['structure'] = Skill(xp: 0, level: 1, count: 0);
    }
    if (!parsedSkills.containsKey('focus')) {
      parsedSkills['focus'] = Skill(xp: 0, level: 1, count: 0);
    }

    return Profile(
      xp: json['xp'] as int? ?? 0,
      level: json['level'] as int? ?? 1,
      prestige: json['prestige'] as int? ?? 0,
      skills: parsedSkills,
      streakDays: json['streakDays'] as int? ?? 0,
      lastActiveDate: json['lastActiveDate'] as String? ?? '',
      name: json['name'] as String? ?? 'Hero',
      charClass: json['charClass'] as String? ?? 'none',
      gold: json['gold'] as int? ?? 0,
      audioVolume: (json['audioVolume'] as num? ?? 0.5).toDouble(),
      isMuted: json['isMuted'] as bool? ?? false,
      activeElixirUntil: json['activeElixirUntil'] as int? ?? 0,
      hasShield: json['hasShield'] as bool? ?? false,
      customRewards: List<String>.from(json['customRewards'] as List? ?? []),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'xp': xp,
      'level': level,
      'prestige': prestige,
      'skills': skills.map((k, v) => MapEntry(k, v.toJson())),
      'streakDays': streakDays,
      'lastActiveDate': lastActiveDate,
      'name': name,
      'charClass': charClass,
      'gold': gold,
      'audioVolume': audioVolume,
      'isMuted': isMuted,
      'activeElixirUntil': activeElixirUntil,
      'hasShield': hasShield,
      'customRewards': customRewards,
    };
  }

  Profile clone() {
    return Profile(
      xp: xp,
      level: level,
      prestige: prestige,
      skills: skills.map((k, v) => MapEntry(k, v.clone())),
      streakDays: streakDays,
      lastActiveDate: lastActiveDate,
      name: name,
      charClass: charClass,
      gold: gold,
      audioVolume: audioVolume,
      isMuted: isMuted,
      activeElixirUntil: activeElixirUntil,
      hasShield: hasShield,
      customRewards: List<String>.from(customRewards),
    );
  }
}
