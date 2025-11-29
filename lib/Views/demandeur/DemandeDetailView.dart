import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';

import '../../Controller/demandeur_controller.dart';
import '../../Model/demande_model.dart';
import '../../config/app_colors.dart';

class DemandeDetailView extends GetView<DemandeurController> {
  const DemandeDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    // Safely get arguments
    final demande = Get.arguments;

    if (demande == null || demande is! DemandeModel) {
      return Scaffold(
        appBar: AppBar(
          title: const Text('Erreur'),
        ),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: AppColors.error),
              const SizedBox(height: 16),
              Text(
                'Demande non trouvée',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Retour'),
              ),
            ],
          ),
        ),
      );
    }

    final canEdit = demande.status.toUpperCase() == 'EN_ATTENTE' ||
        demande.status.toUpperCase() == 'A_MODIFIER';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Détails de la demande'),
        actions: [
          if (canEdit)
            Padding(
              padding: const EdgeInsets.all(8.0),
              child: Center(
                child: Tooltip(
                  message: 'Modifier cette demande',
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Get.toNamed('/demandeur/edit', arguments: demande);
                    },
                    icon: const Icon(Icons.edit, size: 18),
                    label: const Text('Modifier'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.warning,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: Text(
                            demande.name,
                            style: Theme.of(context).textTheme.headlineSmall,
                          ),
                        ),
                        const SizedBox(width: 8),
                        _buildStatusBadge(demande.status),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      demande.description,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Configuration Matérielle',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(context, 'CPU', demande.cpu),
                    const SizedBox(height: 8),
                    _buildInfoRow(context, 'RAM', demande.ram),
                    const SizedBox(height: 8),
                    _buildInfoRow(context, 'Disque', demande.disque),
                    const SizedBox(height: 8),
                    _buildInfoRow(context, 'Type de Disque', demande.typeDisque),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Système d\'exploitation',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    _buildInfoRow(context, 'Type de VM', demande.typeVm),
                    const SizedBox(height: 8),
                    _buildInfoRow(context, 'OS', demande.os),
                    const SizedBox(height: 8),
                    _buildInfoRow(context, 'Version OS', demande.versionOs),
                  ],
                ),
              ),
            ),
            if (demande.besoinsReseau != null ||
                demande.besoinsPareFeu != null ||
                demande.besoinsStockage != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Besoins Spécifiques',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      if (demande.besoinsReseau != null) ...[
                        _buildInfoRow(
                            context, 'Besoins Réseau', demande.besoinsReseau!),
                        const SizedBox(height: 8),
                      ],
                      if (demande.besoinsPareFeu != null) ...[
                        _buildInfoRow(
                            context, 'Besoins Pare-feu', demande.besoinsPareFeu!),
                        const SizedBox(height: 8),
                      ],
                      if (demande.besoinsStockage != null)
                        _buildInfoRow(
                            context, 'Besoins Stockage', demande.besoinsStockage!),
                    ],
                  ),
                ),
              ),
            ],
            if (demande.adresseIp != null ||
                demande.reseau != null ||
                demande.datastore != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Informations Cloud',
                        style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const Divider(height: 24),
                      if (demande.adresseIp != null) ...[
                        _buildInfoRow(
                            context, 'Adresse IP', demande.adresseIp!),
                        const SizedBox(height: 8),
                      ],
                      if (demande.reseau != null) ...[
                        _buildInfoRow(context, 'Réseau', demande.reseau!),
                        const SizedBox(height: 8),
                      ],
                      if (demande.datastore != null)
                        _buildInfoRow(context, 'Datastore', demande.datastore!),
                    ],
                  ),
                ),
              ),
            ],
            if (demande.justificationRefus != null) ...[
              const SizedBox(height: 16),
              Card(
                color: AppColors.error.withOpacity(0.1),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.info_outline, color: AppColors.error),
                          const SizedBox(width: 8),
                          Text(
                            'Justification de Refus',
                            style: Theme.of(context).textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: AppColors.error,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      Text(
                        demande.justificationRefus!,
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ),
              ),
            ],
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Dates',
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Divider(height: 24),
                    if (demande.dateCreation != null)
                      _buildInfoRow(
                        context,
                        'Créé le',
                        _formatDate(demande.dateCreation!),
                      ),
                    if (demande.dateValidation != null) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        'Validé le',
                        _formatDate(demande.dateValidation!),
                      ),
                    ],
                    if (demande.dateProvisionnement != null) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        'Provisionné le',
                        _formatDate(demande.dateProvisionnement!),
                      ),
                    ],
                    if (demande.dateCompletion != null) ...[
                      const SizedBox(height: 8),
                      _buildInfoRow(
                        context,
                        'Complété le',
                        _formatDate(demande.dateCompletion!),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd/MM/yyyy à HH:mm').format(date);
  }

  Widget _buildStatusBadge(String status) {
    Color color;
    String text;

    switch (status.toUpperCase()) {
      case 'VALIDE':
        color = AppColors.success;
        text = 'Validé';
        break;
      case 'EN_PROVISIONNEMENT':
        color = Colors.blue;
        text = 'En Provisionnement';
        break;
      case 'PROVISIONNEE':
        color = AppColors.success;
        text = 'Provisionnée';
        break;
      case 'COMPLETEE':
        color = AppColors.success;
        text = 'Complétée';
        break;
      case 'REFUSEE':
        color = AppColors.error;
        text = 'Refusée';
        break;
      case 'A_MODIFIER':
        color = Colors.orange;
        text = 'À Modifier';
        break;
      case 'EN_VALIDATION':
        color = Colors.purple;
        text = 'En Validation';
        break;
      case 'EN_ATTENTE':
      default:
        color = AppColors.warning;
        text = 'En Attente';
        break;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }

  Widget _buildInfoRow(BuildContext context, String label, String value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          flex: 2,
          child: Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          flex: 3,
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}