import 'package:flutter/material.dart';
import 'widgets/clinic_widgets.dart';

import 'widgets/patient_queue_ticket.dart';

class PatientHomePage extends StatelessWidget {
  const PatientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final scope = ClinicScope.of(context);
    final c = scope.controller;
    // Display the clinic date in Malaysia, regardless of device zone.
    final clinicNow = DateTime.now().toUtc().add(const Duration(hours: 8));
    final today = clinicNow.toIso8601String().substring(0, 10);
    final queues = c.activeQueues;
    final queue = queues.isEmpty ? null : queues.first;
    final clinicStatus = c.data['clinic_status'] as Map?;
    final statusTime = DateTime.tryParse(
      '${clinicStatus?['updated_at']}',
    )?.toUtc().add(const Duration(hours: 8));
    final unread = c
        .rows('notifications')
        .where((n) => n['notification_status'] != 'read')
        .length;

    return ClinicPage(
      title: 'Home',
      action: IconButton(
        tooltip: unread > 0 ? '$unread unread alerts' : 'View alerts',
        onPressed: () => scope.navigate('Alerts'),
        icon: Badge(
          isLabelVisible: unread > 0,
          label: Text('$unread'),
          child: const Icon(Icons.notifications_none_rounded),
        ),
      ),
      children: [
        Text(
          _dateLabel(context, today).toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            letterSpacing: 1.6,
            fontWeight: FontWeight.w600,
            color: Color(0xFF748780),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Hello, ${display(c.profile['name'], 'there')}',
          style: const TextStyle(
            fontSize: 28,
            letterSpacing: -.7,
            fontWeight: FontWeight.w700,
            color: Color(0xFF163E35),
          ),
        ),
        const SizedBox(height: 6),

        PatientQueueTicket(
          queue: queue,
          dateLabel: _dateLabel(context, today),
          onScan: () => scope.navigate('Scan'),
          onDetails: () => scope.navigate('My Queue'),
          stale: c.error != null,
        ),
        const SizedBox(height: 20),
        _HomeCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Heading(Icons.monitor_heart_outlined, 'Clinic right now'),
              const SizedBox(height: 6),
              const Text(
                'Activity across all departments',
                style: TextStyle(fontSize: 12, color: Color(0xFF748780)),
              ),
              const SizedBox(height: 18),
              if (clinicStatus == null)
                const Text(
                  'Clinic activity is not available yet. Pull down to refresh.',
                )
              else ...[
                LayoutBuilder(
                  builder: (context, constraints) => Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final metric in [
                        (
                          'Waiting',
                          clinicStatus['waiting'],
                          Icons.groups_outlined,
                          const Color(0xFF007E69),
                        ),
                        (
                          'In consultation',
                          clinicStatus['in_consultation'],
                          Icons.medical_services_outlined,
                          const Color(0xFF5367B5),
                        ),
                        (
                          'Completed today',
                          clinicStatus['completed_today'],
                          Icons.task_alt_rounded,
                          const Color(0xFF8B651F),
                        ),
                      ])
                        Container(
                          width: constraints.maxWidth < 280
                              ? constraints.maxWidth
                              : (constraints.maxWidth - 16) / 3,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 14,
                          ),
                          decoration: BoxDecoration(
                            color: metric.$4.withValues(alpha: .07),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Icon(metric.$3, color: metric.$4, size: 21),
                              const SizedBox(height: 10),
                              Text(
                                '${metric.$2 ?? '—'}',
                                style: TextStyle(
                                  fontSize: 27,
                                  fontWeight: FontWeight.w700,
                                  color: metric.$4,
                                ),
                              ),
                              Text(
                                metric.$1,
                                style: const TextStyle(
                                  fontSize: 11,
                                  height: 1.4,
                                ),
                              ),
                            ],
                          ),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  c.error != null
                      ? 'Showing the last update. Connection interrupted.'
                      : statusTime == null
                      ? 'Updates automatically while the app is open.'
                      : 'Updated ${statusTime.hour.toString().padLeft(2, '0')}:${statusTime.minute.toString().padLeft(2, '0')} MYT',
                  style: const TextStyle(
                    fontSize: 11,
                    color: Color(0xFF748780),
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  String _dateLabel(BuildContext context, String value) {
    final date = DateTime.tryParse(value);
    return date == null
        ? value
        : MaterialLocalizations.of(context).formatMediumDate(date);
  }
}

class _Heading extends StatelessWidget {
  const _Heading(this.icon, this.title);
  final IconData icon;
  final String title;
  @override
  Widget build(BuildContext context) => Row(
    children: [
      Icon(icon, color: const Color(0xFF008B73), size: 22),
      const SizedBox(width: 10),
      Expanded(
        child: Text(
          title,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: const Color(0xFF163E35),
          ),
        ),
      ),
    ],
  );
}

class _HomeCard extends StatelessWidget {
  const _HomeCard({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => Container(
    margin: const EdgeInsets.only(bottom: 18),
    padding: const EdgeInsets.all(22),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: const Color(0xFFE5EDE9)),
      boxShadow: [
        BoxShadow(
          color: const Color(0xFF164D3D).withValues(alpha: .05),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: DefaultTextStyle.merge(
      style: TextStyle(color: const Color(0xFF50675F), height: 1.45),
      child: child,
    ),
  );
}
