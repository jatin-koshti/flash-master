import 'package:flutter/material.dart';
import '../services/firebase_service.dart';

class SyncStatusBadge extends StatelessWidget {
  final SyncStatus status;
  final VoidCallback onTap;

  const SyncStatusBadge({
    super.key,
    required this.status,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    IconData icon;
    Color color;
    String label;

    switch (status) {
      case SyncStatus.syncing:
        icon = Icons.sync_rounded;
        color = Colors.blue;
        label = 'Syncing...';
        break;
      case SyncStatus.offline:
        icon = Icons.cloud_off_rounded;
        color = Colors.orange;
        label = 'Offline';
        break;
      case SyncStatus.synced:
      default:
        icon = Icons.cloud_done_rounded;
        color = Colors.green;
        label = 'Synced';
        break;
    }

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withAlpha(25),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withAlpha(80), width: 1),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            status == SyncStatus.syncing
                ? SizedBox(
                    width: 12,
                    height: 12,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      valueColor: AlwaysStoppedAnimation<Color>(color),
                    ),
                  )
                : Icon(icon, size: 14, color: color),
            const SizedBox(width: 5),
            Text(
              label,
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
