class DemandeModel {
  final String? id;
  final String? demandeur;
  final String name;
  final String description;
  final String ram;
  final String cpu;
  final String disque;
  final String typeDisque;
  final String typeVm;
  final String os;
  final String versionOs;
  final String? besoinsReseau;
  final String? besoinsPareFeu;
  final String? besoinsStockage;
  final String status;
  final String? adresseIp;
  final String? reseau;
  final String? datastore;
  final String? validateurCloud;
  final String? assigneSupport;
  final String? justificationRefus;
  final DateTime? dateCreation;
  final DateTime? dateValidation;
  final DateTime? dateProvisionnement;
  final DateTime? dateCompletion;

  DemandeModel({
    this.id,
    this.demandeur,
    required this.name,
    required this.description,
    required this.ram,
    required this.cpu,
    required this.disque,
    required this.typeDisque,
    required this.typeVm,
    required this.os,
    required this.versionOs,
    this.besoinsReseau,
    this.besoinsPareFeu,
    this.besoinsStockage,
    this.status = 'EN_ATTENTE',
    this.adresseIp,
    this.reseau,
    this.datastore,
    this.validateurCloud,
    this.assigneSupport,
    this.justificationRefus,
    this.dateCreation,
    this.dateValidation,
    this.dateProvisionnement,
    this.dateCompletion,
  });

  factory DemandeModel.fromJson(Map<String, dynamic> json) {
    // Handle demandeur - can be either a String (ID) or an Object (User)
    String? demandeurId;
    if (json['demandeur'] != null) {
      if (json['demandeur'] is String) {
        demandeurId = json['demandeur'];
      } else if (json['demandeur'] is Map) {
        demandeurId = json['demandeur']['id'];
      }
    }

    // Handle validateurCloud and assigneSupport similarly
    String? validateurCloudId;
    if (json['validateurCloud'] != null) {
      if (json['validateurCloud'] is String) {
        validateurCloudId = json['validateurCloud'];
      } else if (json['validateurCloud'] is Map) {
        validateurCloudId = json['validateurCloud']['id'];
      }
    }

    String? assigneSupportId;
    if (json['assigneSupport'] != null) {
      if (json['assigneSupport'] is String) {
        assigneSupportId = json['assigneSupport'];
      } else if (json['assigneSupport'] is Map) {
        assigneSupportId = json['assigneSupport']['id'];
      }
    }

    return DemandeModel(
      id: json['id'],
      demandeur: demandeurId,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      ram: json['ram'] ?? '',
      cpu: json['cpu'] ?? '',
      disque: json['disque'] ?? '',
      typeDisque: json['typeDisque'] ?? '',
      typeVm: json['typeVm'] ?? '',
      os: json['os'] ?? '',
      versionOs: json['versionOs'] ?? '',
      besoinsReseau: json['besoinsReseau'],
      besoinsPareFeu: json['besoinsPareFeu'],
      besoinsStockage: json['besoinsStockage'],
      status: json['status'] ?? 'EN_ATTENTE',
      adresseIp: json['adresseIp'],
      reseau: json['reseau'],
      datastore: json['datastore'],
      validateurCloud: validateurCloudId,
      assigneSupport: assigneSupportId,
      justificationRefus: json['justificationRefus'],
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : null,
      dateValidation: json['dateValidation'] != null
          ? DateTime.parse(json['dateValidation'])
          : null,
      dateProvisionnement: json['dateProvisionnement'] != null
          ? DateTime.parse(json['dateProvisionnement'])
          : null,
      dateCompletion: json['dateCompletion'] != null
          ? DateTime.parse(json['dateCompletion'])
          : null,
    );
  }

  /// For creating new demandes - includes all fields
  Map<String, dynamic> toJson() {
    return {
      if (id != null) 'id': id,
      if (demandeur != null) 'demandeur': demandeur,
      'name': name,
      'description': description,
      'ram': ram,
      'cpu': cpu,
      'disque': disque,
      'typeDisque': typeDisque,
      'typeVm': typeVm,
      'os': os,
      'versionOs': versionOs,
      if (besoinsReseau != null && besoinsReseau!.isNotEmpty)
        'besoinsReseau': besoinsReseau,
      if (besoinsPareFeu != null && besoinsPareFeu!.isNotEmpty)
        'besoinsPareFeu': besoinsPareFeu,
      if (besoinsStockage != null && besoinsStockage!.isNotEmpty)
        'besoinsStockage': besoinsStockage,
      'status': status,
      if (adresseIp != null) 'adresseIp': adresseIp,
      if (reseau != null) 'reseau': reseau,
      if (datastore != null) 'datastore': datastore,
    };
  }

  /// For updates - only includes editable fields
  Map<String, dynamic> toUpdateJson() {
    return {
      'name': name,
      'description': description,
      'ram': ram,
      'cpu': cpu,
      'disque': disque,
      'typeDisque': typeDisque,
      'typeVm': typeVm,
      'os': os,
      'versionOs': versionOs,
      if (besoinsReseau != null && besoinsReseau!.isNotEmpty)
        'besoinsReseau': besoinsReseau,
      if (besoinsPareFeu != null && besoinsPareFeu!.isNotEmpty)
        'besoinsPareFeu': besoinsPareFeu,
      if (besoinsStockage != null && besoinsStockage!.isNotEmpty)
        'besoinsStockage': besoinsStockage,
    };
  }

  String get statusLabel {
    switch (status) {
      case 'EN_ATTENTE':
        return 'En Attente';
      case 'EN_VALIDATION':
        return 'En Validation';
      case 'A_MODIFIER':
        return 'À Modifier';
      case 'VALIDE':
        return 'Validé';
      case 'EN_PROVISIONNEMENT':
        return 'En Provisionnement';
      case 'PROVISIONNEE':
        return 'Provisionnée';
      case 'REFUSEE':
        return 'Refusée';
      case 'COMPLETEE':
        return 'Complétée';
      default:
        return status;
    }
  }
}