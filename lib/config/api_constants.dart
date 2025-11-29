class ApiConstants {
  static const String baseUrl = 'http://10.100.7.175:8080/api';

  // Timeout duration
  static const Duration timeout = Duration(seconds: 30);

  // Auth endpoints
  static const String login = '/auth/login';
  static const String register = '/auth/register';
  static const String forgotPassword = '/auth/forgot-password';
  static const String resetPassword = '/auth/reset-password';

  // Demande endpoints (CORRECTED)
    static const String createDemande = '/demandes/demandeur/create';
  static const String mesDemandes = '/demandes/demandeur/mes-demandes';
  static String getDemande(String id) => '/demandes/demandeur/$id';
  static String updateDemande(String id) => '/demandes/demandeur/modifier/$id';
  static String deleteDemande(String id) => '/demandes/demandeur/supprimer/$id';

  // Cloud Team endpoints
  static const String demandesEnAttente = '/cloud-team/demandes/en-attente';
  static const String demandesEnValidation = '/cloud-team/demandes/en-validation';
  static String validerDemande(String id) => '/cloud-team/demandes/$id/valider';
  static String refuserDemande(String id) => '/cloud-team/demandes/$id/refuser';
  static String demanderModification(String id) => '/cloud-team/demandes/$id/demander-modification';

  // Support System endpoints (CORRECTED)
  static const String workordersEnAttente = '/support-system/workorders/en-attente';
  static const String mesWorkorders = '/support-system/workorders/mes-workorders';
  static String assignerWorkorder(String id) => '/support-system/workorders/$id/assigner';
  static String demarrerWorkorder(String id) => '/support-system/workorders/$id/demarrer';
  static String completerEtape(String id) => '/support-system/workorders/$id/completer-etape';
  static String creerVm(String id) => '/support-system/workorders/$id/creer-vm';
  static String finaliserWorkorder(String id) => '/support-system/workorders/$id/finaliser';

  // VM endpoints (CORRECTED)
  static const String vms = '/support-system/vms';
  static String getVmsByDemande(String demandeId) => '/support-system/vms/demande/$demandeId';
  static String updateVmStatus(String id) => '/support-system/vms/$id/status';

  // Notification endpoints
  static const String notifications = '/notifications';
  static const String unreadCount = '/notifications/unread/count';
  static String markAsRead(String id) => '/notifications/mark-as-read/$id';
  static const String markAllAsRead = '/notifications/mark-all-as-read';

  // Admin endpoints (CORRECTED)
  static const String dashboardStats = '/admin/dashboard/stats';
  static const String users = '/admin/users';
  static String updateUserRoles(String id) => '/admin/users/$id/roles';
  static const String governanceRules = '/admin/governance-rules';
  static const String activeGovernanceRules = '/admin/governance-rules/active';
  static String updateGovernanceRule(String id) => '/admin/governance-rules/$id';
  static String disableGovernanceRule(String id) => '/admin/governance-rules/$id/disable';
  static const String allDemandes = '/admin/demandes';
  static const String allVms = '/admin/vms';

  // Monitoring endpoints
  static const String collectMetrics = '/monitoring/metrics/collect';
  static String vmMetrics(String id) => '/monitoring/metrics/vm/$id';
  static String vmMetricsRange(String id) => '/monitoring/metrics/vm/$id/range';
  static String metricsBySource(String source) => '/monitoring/metrics/source/$source';
  static const String alerts = '/monitoring/alerts';
  static const String metricsRecent = '/monitoring/metrics/recent';
  static String enableMonitoring(String id) => '/monitoring/vms/$id/enable';
  static String disableMonitoring(String id) => '/monitoring/vms/$id/disable';

  // Headers helper
  static Map<String, String> authHeaders(String token) {
    return {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer $token',
    };
  }

  static Map<String, String> get defaultHeaders {
    return {
      'Content-Type': 'application/json',
    };
  }
}