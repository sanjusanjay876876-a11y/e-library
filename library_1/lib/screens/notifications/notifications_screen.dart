import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:google_fonts/google_fonts.dart';
import '../../config/theme.dart';
import '../../providers/auth_provider.dart';
import '../../providers/notification_provider.dart';
import '../../models/notification_model.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final notifProvider = context.watch<NotificationProvider>();
    final authProvider = context.watch<AuthProvider>();

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 24, 0),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.pop(context),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      margin: const EdgeInsets.only(right: 16),
                      decoration: BoxDecoration(
                        color: isDark ? AppTheme.darkCard : Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: isDark
                            ? []
                            : [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.05),
                                  blurRadius: 12,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                      ),
                      child: Icon(Icons.arrow_back_ios_new_rounded, 
                        color: isDark ? Colors.white : AppTheme.primaryBlue, size: 20),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      'Notifications',
                      style: GoogleFonts.inter(
                        fontSize: 26,
                        fontWeight: FontWeight.w900,
                        color: isDark ? Colors.white : AppTheme.primaryBlue,
                        letterSpacing: -0.5,
                      ),
                    ),
                  ),
                  if (notifProvider.unreadCount > 0)
                    TextButton(
                      onPressed: () {
                        if (authProvider.user != null) {
                          notifProvider.markAllAsRead(authProvider.user!.uid);
                        }
                      },
                      child: Text(
                        'Mark All Read',
                        style: GoogleFonts.inter(
                          color: AppTheme.accentTeal,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 4),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                '${notifProvider.unreadCount} unread notifications',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[500]),
              ),
            ),
            const SizedBox(height: 16),

            Expanded(
              child: notifProvider.notifications.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(Icons.notifications_none_rounded, size: 64, color: Colors.grey[400]),
                          const SizedBox(height: 16),
                          Text('No Notifications',
                              style: GoogleFonts.inter(fontSize: 18, fontWeight: FontWeight.w600, color: Colors.grey[500])),
                          const SizedBox(height: 8),
                          Text("You're all caught up!",
                              style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[400])),
                        ],
                      ),
                    )
                  : ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 24),
                      itemCount: notifProvider.notifications.length,
                      itemBuilder: (context, index) {
                        final notif = notifProvider.notifications[index];
                        return _buildNotificationCard(context, notif, isDark, notifProvider);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(
      BuildContext context, NotificationModel notif, bool isDark, NotificationProvider provider) {
    final timeDiff = DateTime.now().difference(notif.createdAt);
    String timeAgo;
    if (timeDiff.inMinutes < 60) {
      timeAgo = '${timeDiff.inMinutes}m ago';
    } else if (timeDiff.inHours < 24) {
      timeAgo = '${timeDiff.inHours}h ago';
    } else {
      timeAgo = '${timeDiff.inDays}d ago';
    }

    return GestureDetector(
      onTap: () {
        if (!notif.isRead) provider.markAsRead(notif.id);
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: notif.isRead
              ? (isDark ? AppTheme.darkCard : Colors.white)
              : (isDark ? AppTheme.primaryBlue.withValues(alpha: 0.15) : AppTheme.primaryBlue.withValues(alpha: 0.05)),
          borderRadius: BorderRadius.circular(16),
          border: !notif.isRead
              ? Border.all(color: AppTheme.primaryBlue.withValues(alpha: 0.2))
              : null,
          boxShadow: isDark
              ? []
              : [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.04),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: AppTheme.accentTeal.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                _getNotifIcon(notif.title),
                color: AppTheme.accentTeal,
                size: 22,
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          notif.title,
                          style: GoogleFonts.inter(
                            fontWeight: notif.isRead ? FontWeight.w500 : FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                      if (!notif.isRead)
                        Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: AppTheme.accentTeal,
                            shape: BoxShape.circle,
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    notif.body,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: GoogleFonts.inter(
                      fontSize: 13,
                      color: isDark ? Colors.grey[400] : Colors.grey[600],
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    timeAgo,
                    style: GoogleFonts.inter(fontSize: 11, color: Colors.grey[500]),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getNotifIcon(String title) {
    final lower = title.toLowerCase();
    if (lower.contains('new')) return Icons.new_releases_outlined;
    if (lower.contains('update')) return Icons.update_outlined;
    if (lower.contains('welcome')) return Icons.celebration_outlined;
    return Icons.notifications_outlined;
  }
}
