import 'package:flutter/material.dart';
import 'package:iconsax/iconsax.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gap/gap.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../../core/providers/service_providers.dart';
import '../../models/report_model.dart';

class ReportedContentScreen extends ConsumerWidget {
  const ReportedContentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsStream = ref.watch(adminServiceProvider).getReportsStream();
    const primaryColor = Color(0xFF1E3A8A);
    const bgColor = Color(0xF9FAFBFF);

    return Scaffold(
      backgroundColor: bgColor,
      appBar: AppBar(
        elevation: 0,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.transparent,
        title: const Text(
          "Report Management",
          style: TextStyle(
            color: Color(0xFF111827),
            fontSize: 24,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: StreamBuilder<List<ReportModel>>(
        stream: reportsStream,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator(color: primaryColor));
          }

          final reports = snapshot.data?.where((r) => r.status == 'pending').toList() ?? [];

          if (reports.isEmpty) {
            return _buildEmptyState();
          }

          return ListView.separated(
            padding: const EdgeInsets.all(20),
            itemCount: reports.length,
            separatorBuilder: (context, index) => const Gap(16),
            itemBuilder: (context, index) {
              final report = reports[index];
              return _ReportCard(
                report: report,
                onDismiss: () => _confirmDismiss(context, ref, report),
                onAction: () => _showActionSheet(context, ref, report),
              );
            },
          );
        },
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Iconsax.shield_tick, size: 64, color: Colors.grey[300]),
          const Gap(16),
          Text(
            "Community is safe! No pending reports.",
            style: TextStyle(color: Colors.grey[500], fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _confirmDismiss(BuildContext context, WidgetRef ref, ReportModel report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Dismiss Report?"),
        content: const Text("This will mark the report as ignored. No content will be deleted."),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).resolveReport(report.id, 'ignored');
              if (context.mounted) context.pop();
            },
            child: const Text("Dismiss"),
          ),
        ],
      ),
    );
  }

  void _showActionSheet(BuildContext context, WidgetRef ref, ReportModel report) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => Container(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              "Report Actions",
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const Gap(16),
            ListTile(
              leading: const Icon(Iconsax.eye, color: Color(0xFF1E3A8A)),
              title: const Text("View Content"),
              onTap: () {
                context.pop();
                if (report.contentType == 'post') {
                  context.push('/post-details/${report.contentId}');
                } else if (report.contentType == 'user') {
                  context.push('/user-profile/${report.contentId}');
                }
              },
            ),
            ListTile(
              leading: const Icon(Iconsax.trash, color: Color(0xFFEF4444)),
              title: const Text("Delete Content Permanently"),
              onTap: () async {
                context.pop();
                _confirmDeleteContent(context, ref, report);
              },
            ),
            if (report.contentType != 'user')
              ListTile(
                leading: const Icon(Iconsax.user_minus, color: Color(0xFF111827)),
                title: const Text("Ban Author"),
                onTap: () {
                   context.pop();
                   // In a real app, you'd fetch the author ID from the content
                   // For now, let's assume we can navigate to content details to ban
                   ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("Please view content to ban author")));
                },
              ),
          ],
        ),
      ),
    );
  }

  void _confirmDeleteContent(BuildContext context, WidgetRef ref, ReportModel report) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Confirm Deletion"),
        content: Text("Permanently delete this ${report.contentType}? This will also resolve the report."),
        actions: [
          TextButton(onPressed: () => context.pop(), child: const Text("Cancel")),
          TextButton(
            onPressed: () async {
              await ref.read(adminServiceProvider).deleteContent(report.contentId, report.contentType);
              await ref.read(adminServiceProvider).resolveReport(report.id, 'resolved');
              if (context.mounted) context.pop();
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }
}

class _ReportCard extends StatelessWidget {
  final ReportModel report;
  final VoidCallback onDismiss;
  final VoidCallback onAction;

  const _ReportCard({
    required this.report,
    required this.onDismiss,
    required this.onAction,
  });

  @override
  Widget build(BuildContext context) {
    final dateStr = DateFormat('MMM dd, HH:mm').format(
      DateTime.fromMillisecondsSinceEpoch(report.timestamp)
    );

    IconData typeIcon;
    Color typeColor;
    switch (report.contentType.toLowerCase()) {
      case 'post':
        typeIcon = Iconsax.document_text;
        typeColor = const Color(0xFF3B82F6);
        break;
      case 'user':
        typeIcon = Iconsax.user;
        typeColor = const Color(0xFF1E3A8A);
        break;
      case 'comment':
        typeIcon = Iconsax.message;
        typeColor = const Color(0xFF14B8A6);
        break;
      default:
        typeIcon = Iconsax.info_circle;
        typeColor = const Color(0xFF6B7280);
    }

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: typeColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(typeIcon, color: typeColor, size: 20),
                ),
                const Gap(12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Reported ${report.contentType}",
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                      ),
                      Text(dateStr, style: const TextStyle(color: Color(0xFF9CA3AF), fontSize: 11)),
                    ],
                  ),
                ),
                _StatusBadge(status: report.status),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "Reason:",
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.grey[600]),
                ),
                Text(
                  report.reason,
                  style: const TextStyle(fontSize: 14, color: Color(0xFF1F2937)),
                ),
                const Gap(8),
                Text(
                  "Reporter: ${report.reporterName}",
                  style: TextStyle(fontSize: 12, color: Colors.grey[500]),
                ),
              ],
            ),
          ),
          const Gap(16),
          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onDismiss,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        top: BorderSide(color: Color(0xFFF3F4F6)),
                        right: BorderSide(color: Color(0xFFF3F4F6)),
                      ),
                    ),
                    child: const Center(
                      child: Text(
                        "Dismiss",
                        style: TextStyle(color: Color(0xFF6B7280), fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ),
              Expanded(
                child: InkWell(
                  onTap: onAction,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    decoration: const BoxDecoration(
                      border: Border(top: BorderSide(color: Color(0xFFF3F4F6))),
                    ),
                    child: const Center(
                      child: Text(
                        "Take Action",
                        style: TextStyle(color: Color(0xFFEF4444), fontWeight: FontWeight.w600, fontSize: 13),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StatusBadge extends StatelessWidget {
  final String status;
  const _StatusBadge({required this.status});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF59E0B).withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.bold,
          color: Color(0xFFF59E0B),
        ),
      ),
    );
  }
}
