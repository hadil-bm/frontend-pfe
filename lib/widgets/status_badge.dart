import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../config/app_colors.dart';
import '../utils/AppText.dart';

class StatusBadge extends StatelessWidget {
  final String status;
  final bool isSmall;

  const StatusBadge({
    super.key,
    required this.status,
    this.isSmall = false,
  });

  @override
  Widget build(BuildContext context) {
    final color = AppColors.getStatusColor(status);
    final translationKey = _getStatusTranslationKey(status);

    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: isSmall ? 8 : 12,
        vertical: isSmall ? 4 : 6,
      ),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            color.withOpacity(0.8),
            color,
          ],
        ),
        borderRadius: BorderRadius.circular(8),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            blurRadius: 4,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: AppText(
        translationKey,
        style: TextStyle(
          color: Colors.white,
          fontSize: isSmall ? 11 : 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  String _getStatusTranslationKey(String status) {
    switch (status.toUpperCase()) {
      case 'EN_ATTENTE':
        return 'pending';
      case 'EN_VALIDATION':
        return 'in_validation';
      case 'A_MODIFIER':
        return 'request_modification';
      case 'VALIDE':
        return 'approved';
      case 'EN_PROVISIONNEMENT':
        return 'in_progress';
      case 'PROVISIONNEE':
        return 'provisionnee';
      case 'REFUSEE':
        return 'rejected';
      case 'COMPLETEE':
        return 'completed';
      case 'RUNNING':
        return 'in_progress';
      case 'STOPPED':
        return 'pending';
      case 'CREATED':
        return 'approved';
      case 'ERROR':
        return 'error';
      case 'DELETED':
        return 'rejected';
      default:
        return status.toLowerCase();
    }
  }
}