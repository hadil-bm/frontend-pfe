class VmModel {
  final String? id;
  final String? vmId;
  final String name;
  final String? demandeId;
  final String ram;
  final String cpu;
  final String disque;
  final String typeDisque;
  final String typeVm;
  final String os;
  final String versionOs;
  final String? adresseIp;
  final String? reseau;
  final String? datastore;
  final String status;
  final bool monitored;
  final Map<String, dynamic>? metrics;
  final DateTime? dateCreation;
  final DateTime? dateModification;

  VmModel({
    this.id,
    this.vmId,
    required this.name,
    this.demandeId,
    required this.ram,
    required this.cpu,
    required this.disque,
    required this.typeDisque,
    required this.typeVm,
    required this.os,
    required this.versionOs,
    this.adresseIp,
    this.reseau,
    this.datastore,
    this.status = 'CREATED',
    this.monitored = false,
    this.metrics,
    this.dateCreation,
    this.dateModification,
  });

  factory VmModel.fromJson(Map<String, dynamic> json) {
    return VmModel(
      id: json['id'],
      vmId: json['vmId'],
      name: json['name'] ?? '',
      demandeId: json['demandeId'],
      ram: json['ram'] ?? '',
      cpu: json['cpu'] ?? '',
      disque: json['disque'] ?? '',
      typeDisque: json['typeDisque'] ?? '',
      typeVm: json['typeVm'] ?? '',
      os: json['os'] ?? '',
      versionOs: json['versionOs'] ?? '',
      adresseIp: json['adresseIp'],
      reseau: json['reseau'],
      datastore: json['datastore'],
      status: json['status'] ?? 'CREATED',
      monitored: json['monitored'] ?? false,
      metrics: json['metrics'],
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : null,
      dateModification: json['dateModification'] != null
          ? DateTime.parse(json['dateModification'])
          : null,
    );
  }

  String get statusLabel {
    switch (status) {
      case 'CREATED':
        return 'Créée';
      case 'RUNNING':
        return 'En cours';
      case 'STOPPED':
        return 'Arrêtée';
      case 'ERROR':
        return 'Erreur';
      case 'DELETED':
        return 'Supprimée';
      default:
        return status;
    }
  }
}