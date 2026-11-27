import 'package:flutter/material.dart';
import 'clinic_widgets.dart';

/// A patient ticket using only the patient's own queue information.
class PatientQueueTicket extends StatelessWidget {
  const PatientQueueTicket({
    super.key,
    required this.queue,
    required this.dateLabel,
    required this.onScan,
    required this.onDetails,
    this.stale = false,
  });

  final Record? queue;
  final String dateLabel;
  final VoidCallback onScan;
  final VoidCallback onDetails;
  final bool stale;

  static const green = Color(0xFF007E69);
  static const ink = Color(0xFF163E35);

  @override
  Widget build(BuildContext context) {
    final q = queue;
    final called = q?['queue_status'] == 'called';
    final consulting = q?['queue_status'] == 'in_consultation';
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFDCEBE4)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0C164D3D),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF009C80), Color(0xFF006B59)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(9),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: .16),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Icon(
                        Icons.confirmation_number_outlined,
                        color: Colors.white,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'SQS',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 24,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 2,
                            ),
                          ),
                          Text(
                            'YOUR QUEUE TICKET',
                            style: TextStyle(
                              color: Color(0xFFD4F5E9),
                              fontSize: 10,
                              letterSpacing: 1.4,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const Icon(
                      Icons.local_hospital_outlined,
                      color: Color(0xFFD4F5E9),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
                Text(
                  display(q?['department_name'], 'University Health Centre'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dateLabel,
                  style: const TextStyle(
                    color: Color(0xFFD4F5E9),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(24, 24, 24, 22),
            child: Column(
              children: [
                Text(
                  q == null ? 'READY WHEN YOU ARRIVE' : 'YOUR QUEUE NUMBER',
                  style: const TextStyle(
                    color: Color(0xFF748780),
                    fontSize: 11,
                    letterSpacing: 1.5,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 12),
                if (q == null) ...[
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: const BoxDecoration(
                      color: Color(0xFFEDF8F3),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.qr_code_scanner_rounded,
                      size: 38,
                      color: green,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'No active queue',
                    style: TextStyle(
                      color: ink,
                      fontSize: 23,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Scan the clinic QR code when you arrive.\nYour queue ticket will appear here.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Color(0xFF50675F),
                      height: 1.5,
                      fontSize: 13,
                    ),
                  ),
                ] else ...[
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      display(q['queue_number'], 'Not assigned'),
                      style: const TextStyle(
                        color: ink,
                        fontSize: 64,
                        height: 1.1,
                        letterSpacing: 2,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  StatusBadge('${q['queue_status']}'),
                  const SizedBox(height: 12),
                  Text(
                    called
                        ? 'It is your turn. Please proceed to your assigned room.'
                        : consulting
                        ? 'Your consultation is in progress.'
                        : q['queue_status'] == 'skipped'
                        ? 'Your turn was missed. Please check with clinic staff.'
                        : 'You are in line. Please watch for your call.',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: Color(0xFF50675F),
                      fontSize: 13,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 16),
            child: SizedBox(
              height: 12,
              child: CustomPaint(painter: _TicketPerforation()),
            ),
          ),
          if (q != null)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              child: LayoutBuilder(
                builder: (context, bounds) {
                  final items = [
                    _TicketMetric(
                      'People ahead',
                      display(q['people_ahead'], '—'),
                      'patients',
                      Icons.people_outline,
                    ),
                    _TicketMetric(
                      'Estimated wait',
                      called || consulting
                          ? '—'
                          : display(q['estimated_waiting_time'], '—'),
                      'minutes',
                      Icons.schedule_rounded,
                    ),
                    _TicketMetric(
                      'Your room',
                      display(q['room_name'], '—'),
                      q['room_name'] == null ? 'not assigned' : 'assigned room',
                      Icons.meeting_room_outlined,
                    ),
                  ];
                  return Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final item in items)
                        SizedBox(
                          width:
                              bounds.maxWidth < 220 ||
                                  MediaQuery.textScalerOf(context).scale(12) >
                                      18
                              ? bounds.maxWidth
                              : (bounds.maxWidth - 16) / 3,
                          child: item,
                        ),
                    ],
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                    backgroundColor: green,
                    foregroundColor: Colors.white,
                    minimumSize: const Size(0, 48),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onPressed: q == null ? onScan : onDetails,
                  icon: Icon(
                    q == null
                        ? Icons.qr_code_scanner
                        : Icons.confirmation_number_outlined,
                    size: 20,
                  ),
                  label: Text(
                    q == null ? 'Scan clinic QR' : 'View queue details',
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  stale
                      ? 'Connection interrupted. Showing the last update.'
                      : q == null
                      ? 'Check in at the clinic to join the queue.'
                      : called || consulting
                      ? 'Follow the instructions from clinic staff.'
                      : 'Estimated times may change. Thank you for waiting.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 11,
                    height: 1.4,
                    color: stale
                        ? const Color(0xFF8B651F)
                        : const Color(0xFF748780),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketMetric extends StatelessWidget {
  const _TicketMetric(this.label, this.value, this.unit, this.icon);
  final String label, value, unit;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
    decoration: BoxDecoration(
      color: const Color(0xFFF0F7F3),
      borderRadius: BorderRadius.circular(12),
    ),
    child: Column(
      children: [
        Icon(icon, size: 19, color: PatientQueueTicket.green),
        const SizedBox(height: 8),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: Color(0xFF50675F)),
        ),
        const SizedBox(height: 8),
        Text(
          value,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: PatientQueueTicket.ink,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          unit,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 10, color: Color(0xFF748780)),
        ),
      ],
    ),
  );
}

class _TicketPerforation extends CustomPainter {
  const _TicketPerforation();
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFD6E8DF)
      ..strokeWidth = 1;
    for (double x = 0; x < size.width; x += 10) {
      canvas.drawLine(
        Offset(x, size.height / 2),
        Offset((x + 5).clamp(0, size.width), size.height / 2),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_TicketPerforation oldDelegate) => false;
}
