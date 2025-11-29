class WorkOrderModel {
  final String? id;
  final DemandeInfo? demande;
  final AssigneInfo? assigne;
  final String? titre;
  final String? description;
  final String status;
  final List<String> etapes;
  final List<String> etapesCompletees;
  final List<VmInfo>? vmsCreees;  // Changed from List<String> to List<VmInfo>
  final String? resultat;
  final String? erreur;
  final DateTime? dateCreation;
  final DateTime? dateDebut;
  final DateTime? dateCompletion;

  WorkOrderModel({
    this.id,
    this.demande,
    this.assigne,
    this.titre,
    this.description,
    this.status = 'EN_ATTENTE',
    required this.etapes,
    this.etapesCompletees = const [],
    this.vmsCreees,
    this.resultat,
    this.erreur,
    this.dateCreation,
    this.dateDebut,
    this.dateCompletion,
  });

  factory WorkOrderModel.fromJson(Map<String, dynamic> json) {
    return WorkOrderModel(
      id: json['id'],
      demande: json['demande'] != null
          ? DemandeInfo.fromJson(json['demande'])
          : null,
      assigne: json['assigne'] != null
          ? AssigneInfo.fromJson(json['assigne'])
          : null,
      titre: json['titre'],
      description: json['description'],
      status: json['status'] ?? 'EN_ATTENTE',
      etapes: List<String>.from(json['etapes'] ?? []),
      etapesCompletees: List<String>.from(json['etapesCompletees'] ?? []),
      vmsCreees: json['vmsCreees'] != null
          ? (json['vmsCreees'] as List)
          .map((vm) => VmInfo.fromJson(vm))
          .toList()
          : null,
      resultat: json['resultat'],
      erreur: json['erreur'],
      dateCreation: json['dateCreation'] != null
          ? DateTime.parse(json['dateCreation'])
          : null,
      dateDebut: json['dateDebut'] != null
          ? DateTime.parse(json['dateDebut'])
          : null,
      dateCompletion: json['dateCompletion'] != null
          ? DateTime.parse(json['dateCompletion'])
          : null,
    );
  }

  // Helper getters
  String? get demandeId => demande?.id;
  String? get assigneId => assigne?.id;
  String? get assigneName => assigne?.username;

  int get progressPercentage {
    if (etapes.isEmpty) return 0;
    return ((etapesCompletees.length / etapes.length) * 100).round();
  }

  String get statusLabel {
    switch (status) {
      case 'EN_ATTENTE':
        return 'En Attente';
      case 'EN_COURS':
        return 'En Cours';
      case 'COMPLETE':
        return 'Complété';
      case 'ERREUR':
        return 'Erreur';
      default:
        return status;
    }
  }
}

// VM Info - minimal representation within WorkOrder
class VmInfo {
  final String? id;
  final String? vmName;
  final String? vmId;
  final String? status;

  VmInfo({
    this.id,
    this.vmName,
    this.vmId,
    this.status,
  });

  factory VmInfo.fromJson(Map<String, dynamic> json) {
    return VmInfo(
      id: json['id'],
      vmName: json['vmName'],
      vmId: json['vmId'],
      status: json['status'],
    );
  }
}

// Supporting classes for nested objects
class DemandeInfo {
  final String? id;
  final String? name;
  final String? description;
  final String? status;
  final DemandeurInfo? demandeur;

  DemandeInfo({
    this.id,
    this.name,
    this.description,
    this.status,
    this.demandeur,
  });

  factory DemandeInfo.fromJson(Map<String, dynamic> json) {
    return DemandeInfo(
      id: json['id'],
      name: json['name'],
      description: json['description'],
      status: json['status'],
      demandeur: json['demandeur'] != null
          ? DemandeurInfo.fromJson(json['demandeur'])
          : null,
    );
  }
}

class DemandeurInfo {
  final String? id;
  final String? username;
  final String? email;

  DemandeurInfo({
    this.id,
    this.username,
    this.email,
  });

  factory DemandeurInfo.fromJson(Map<String, dynamic> json) {
    return DemandeurInfo(
      id: json['id'],
      username: json['username'],
      email: json['email'],
    );
  }
}

class AssigneInfo {
  final String? id;
  final String? username;
  final String? email;
  final List<String>? roles;

  AssigneInfo({
    this.id,
    this.username,
    this.email,
    this.roles,
  });

  factory AssigneInfo.fromJson(Map<String, dynamic> json) {
    return AssigneInfo(
      id: json['id'],
      username: json['username'],
      email: json['email'],
      roles: json['roles'] != null
          ? List<String>.from(json['roles'])
          : null,
    );
  }
}