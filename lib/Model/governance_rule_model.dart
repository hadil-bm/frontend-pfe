class GovernanceRuleModel {
  final String? id;
  final String nom;
  final String type;
  final int? maxRam;
  final int? maxCpu;
  final int? maxDisk;
  final bool? requireFirewall;
  final bool? requireEncryption;
  final List<String>? allowedNetworks;
  final bool active;
  final String? createdBy;
  final DateTime? dateCreation;

  GovernanceRuleModel({
    this.id,
    required this.nom,
    required this.type,
    this.maxRam,
    this.maxCpu,
    this.maxDisk,
    this.requireFirewall,
    this.requireEncryption,
    this.allowedNetworks,
    this.active = true,
    this.createdBy,
    this.dateCreation,
  });

  factory GovernanceRuleModel.fromJson(Map<String, dynamic> json) {
    return GovernanceRuleModel(
      id: json['id'],
      nom: json['nom'] ?? '',
      type: json['type'] ?? '',
      maxRam: json['maxRam'],
      maxCpu: json['maxCpu'],
      maxDisk: json['maxDisk'],
      requireFirewall: json['requireFirewall'],
      requireEncryption: json['requireEncryption'],
      allowedNetworks: json['allowedNetworks'] != null
          ? List<String>.from(json['allowedNetworks'])
          : null,
      active: json['active'] ?? true,
      createdBy: json['createdBy'],
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      'nom': nom,
      'type': type,
      if (maxRam != null) 'maxRam': maxRam,
      if (maxCpu != null) 'maxCpu': maxCpu,
      if (maxDisk != null) 'maxDisk': maxDisk,
      if (requireFirewall != null) 'requireFirewall': requireFirewall,
      if (requireEncryption != null) 'requireEncryption': requireEncryption,
      if (allowedNetworks != null) 'allowedNetworks': allowedNetworks,
      'active': active,
    };
  }
}