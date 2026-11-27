import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../controller/chat_controller.dart';

class ChatCompanionHost extends StatelessWidget {
  const ChatCompanionHost({
    super.key,
    required this.enabled,
    required this.controller,
    required this.navigate,
    required this.child,
  });
  final bool enabled;
  final ChatController controller;
  final void Function(String) navigate;
  final Widget child;
  @override
  Widget build(BuildContext context) => enabled
      ? ChatCompanion(controller: controller, navigate: navigate, child: child)
      : child;
}

class ChatCompanion extends StatefulWidget {
  const ChatCompanion({
    super.key,
    required this.controller,
    required this.navigate,
    required this.child,
  });
  final ChatController controller;
  final void Function(String) navigate;
  final Widget child;
  @override
  State<ChatCompanion> createState() => _ChatCompanionState();
}

class _ChatCompanionState extends State<ChatCompanion> {
  Offset position = const Offset(1, 1);
  final input = TextEditingController();
  final scroll = ScrollController();
  int messageCount = 0;
  @override
  void initState() {
    super.initState();
    widget.controller.addListener(changed);
  }

  void changed() {
    if (!widget.controller.opened) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    if (messageCount != widget.controller.messages.length ||
        widget.controller.busy) {
      messageCount = widget.controller.messages.length;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && scroll.hasClients) {
          scroll.animateTo(
            scroll.position.maxScrollExtent,
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeOut,
          );
        }
      });
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(changed);
    input.dispose();
    scroll.dispose();
    super.dispose();
  }

  void send([String? text]) {
    final value = text ?? input.text;
    if (value.trim().isEmpty || widget.controller.busy) return;
    input.clear();
    widget.controller.send(value);
  }

  void navigate(String page) {
    widget.controller.minimize();
    widget.navigate(page);
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: widget.controller,
    builder: (context, _) => LayoutBuilder(
      builder: (context, bounds) {
        final c = widget.controller;
        final maxX = math.max(0.0, bounds.maxWidth - 104);
        final maxY = math.max(0.0, bounds.maxHeight - 104);
        return PopScope(
          canPop: !c.opened,
          onPopInvokedWithResult: (didPop, result) {
            if (!didPop) c.minimize();
          },
          child: Stack(
            children: [
              Positioned.fill(child: widget.child),
              if (!c.opened)
                Positioned(
                  left: 12 + position.dx * maxX,
                  top: 12 + position.dy * maxY,
                  child: GestureDetector(
                    onPanUpdate: (event) => setState(
                      () => position = Offset(
                        maxX == 0
                            ? 0
                            : (position.dx + event.delta.dx / maxX).clamp(0, 1),
                        maxY == 0
                            ? 0
                            : (position.dy + event.delta.dy / maxY).clamp(0, 1),
                      ),
                    ),
                    child: Tooltip(
                      message: 'Ask SQS — tap to chat, drag to move',
                      child: Material(
                        color: Colors.transparent,
                        shape: const CircleBorder(),
                        child: InkWell(
                          key: const Key('chat-bubble'),
                          customBorder: const CircleBorder(),
                          onTap: c.open,
                          child: const SizedBox(
                            width: 80,
                            height: 80,
                            child: Center(child: CompanionAvatar(size: 80)),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (c.opened) ...[
                Positioned.fill(
                  child: GestureDetector(
                    onTap: c.minimize,
                    child: Container(color: Colors.black26),
                  ),
                ),
                Align(
                  alignment: Alignment.bottomRight,
                  child: SizedBox(
                    width: math.min(bounds.maxWidth, 480),
                    height: bounds.maxHeight,
                    child: Material(
                      color: const Color(0xFFF3F8F5),
                      elevation: 12,
                      borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(24),
                      ),
                      clipBehavior: Clip.antiAlias,
                      child: Column(
                        children: [
                          const SizedBox(height: 8),
                          Container(
                            width: 34,
                            height: 4,
                            decoration: BoxDecoration(
                              color: Colors.blueGrey.shade200,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 14, 8, 16),
                            child: Row(
                              children: [
                                CompanionAvatar(size: 52, thinking: c.busy),
                                const SizedBox(width: 12),
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Ask SQS',
                                        style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 18,
                                        ),
                                      ),
                                      SizedBox(height: 3),
                                      Text(
                                        'Your patient companion',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF748780),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                IconButton(
                                  tooltip: c.language == 'en'
                                      ? 'Clear conversation'
                                      : 'Kosongkan perbualan',
                                  onPressed: c.busy ? null : c.clear,
                                  icon: const Icon(
                                    Icons.delete_outline_rounded,
                                  ),
                                  color: const Color(0xFF748780),
                                ),
                                IconButton(
                                  tooltip: 'Minimize chat',
                                  onPressed: c.minimize,
                                  icon: const Icon(Icons.remove),
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                            child: Row(
                              children: [
                                Tooltip(
                                  message: c.language == 'en'
                                      ? 'Reply language'
                                      : 'Bahasa balasan',
                                  child: const Icon(
                                    Icons.translate_rounded,
                                    size: 20,
                                    color: Color(0xFF007E69),
                                  ),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: SegmentedButton<String>(
                                    segments: const [
                                      ButtonSegment(
                                        value: 'en',
                                        label: Text('English'),
                                      ),
                                      ButtonSegment(
                                        value: 'ms',
                                        label: Text('Bahasa Melayu'),
                                      ),
                                    ],
                                    selected: {c.language},
                                    onSelectionChanged: (selection) =>
                                        c.setLanguage(selection.first),
                                    showSelectedIcon: false,
                                    style: ButtonStyle(
                                      minimumSize: const WidgetStatePropertyAll(
                                        Size(0, 44),
                                      ),
                                      visualDensity: VisualDensity.standard,
                                      textStyle: WidgetStatePropertyAll(
                                        Theme.of(
                                          context,
                                        ).textTheme.labelLarge!.copyWith(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      side: const WidgetStatePropertyAll(
                                        BorderSide(color: Color(0xFFD6E8DF)),
                                      ),
                                      backgroundColor:
                                          WidgetStateProperty.resolveWith(
                                            (states) =>
                                                states.contains(
                                                  WidgetState.selected,
                                                )
                                                ? const Color(0xFF007E69)
                                                : Colors.white,
                                          ),
                                      foregroundColor:
                                          WidgetStateProperty.resolveWith(
                                            (states) =>
                                                states.contains(
                                                  WidgetState.selected,
                                                )
                                                ? Colors.white
                                                : const Color(0xFF50675F),
                                          ),
                                      shape: WidgetStatePropertyAll(
                                        RoundedRectangleBorder(
                                          borderRadius: BorderRadius.circular(
                                            12,
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Expanded(
                            child: ListView(
                              controller: scroll,
                              padding: const EdgeInsets.all(20),
                              children: [
                                if (c.messages.isEmpty) ...[
                                  const SizedBox(height: 16),
                                  const Center(
                                    child: CompanionAvatar(size: 132),
                                  ),
                                  const SizedBox(height: 18),
                                  Text(
                                    c.language == 'en'
                                        ? 'A little help, right here.'
                                        : 'Sedia membantu anda.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 23,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF163E35),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    c.language == 'en'
                                        ? 'Queues, appointments, and finding your way.'
                                        : 'Giliran, janji temu dan panduan aplikasi.',
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF748780),
                                      height: 1.5,
                                    ),
                                  ),
                                  const SizedBox(height: 24),
                                ],
                                _message(
                                  c.language == 'en'
                                      ? 'Hi! I’m SQS chatbot. What can I help you with today?'
                                      : 'Hai! Saya Chatbot SQS. Apa yang boleh saya bantu hari ini?',
                                  false,
                                ),
                                for (final m in c.messages)
                                  _message(
                                    m['text']!,
                                    m['role'] == 'user',
                                    failed: m['failed'] == 'true',
                                  ),
                                if (c.busy)
                                  const Padding(
                                    padding: EdgeInsets.all(12),
                                    child: Row(
                                      children: [
                                        SizedBox(
                                          width: 16,
                                          height: 16,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                          ),
                                        ),
                                        SizedBox(width: 10),
                                        Text('Ask SQS is thinking…'),
                                      ],
                                    ),
                                  ),
                                if (c.error != null)
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    margin: const EdgeInsets.only(bottom: 12),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFEDEA),
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(c.error!),
                                        TextButton(
                                          onPressed: c.busy ? null : c.retry,
                                          child: const Text('Retry'),
                                        ),
                                      ],
                                    ),
                                  ),
                                if (c.context?['next_appointment'] is Map)
                                  _appointmentCard(
                                    c.context!['next_appointment'] as Map,
                                  ),
                              ],
                            ),
                          ),
                          const Divider(height: 1),
                          Container(
                            color: Colors.white,
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                Expanded(
                                  child: TextField(
                                    key: const Key('chat-input'),
                                    controller: input,
                                    minLines: 1,
                                    maxLines: 3,
                                    maxLength: 2000,
                                    textInputAction: TextInputAction.send,
                                    onSubmitted: (_) => send(),
                                    decoration: InputDecoration(
                                      filled: true,
                                      fillColor: const Color(0xFFF1F6F4),
                                      contentPadding:
                                          const EdgeInsets.symmetric(
                                            horizontal: 18,
                                            vertical: 15,
                                          ),
                                      counterText: '',
                                      hintText: c.language == 'en'
                                          ? 'Ask about SQS…'
                                          : 'Tanya tentang SQS…',
                                      border: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: BorderSide.none,
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(24),
                                        borderSide: const BorderSide(
                                          color: Color(0xFF00A88B),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                IconButton.filled(
                                  style: IconButton.styleFrom(
                                    backgroundColor: const Color(0xFF007E69),
                                    foregroundColor: Colors.white,
                                    minimumSize: const Size(48, 48),
                                  ),
                                  tooltip: 'Send message',
                                  onPressed: c.busy ? null : () => send(),
                                  icon: const Icon(Icons.arrow_upward_rounded),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            width: double.infinity,
                            color: Colors.white,
                            child: const SafeArea(
                              top: false,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(16, 0, 16, 12),
                                child: Text(
                                  'AI can make mistakes. Verify important details with clinic staff.',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.blueGrey,
                                  ),
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    ),
  );

  Widget _message(String text, bool user, {bool failed = false}) => Align(
    alignment: user ? Alignment.centerRight : Alignment.centerLeft,
    child: Container(
      margin: EdgeInsets.only(
        bottom: 16,
        left: user ? 28 : 0,
        right: user ? 0 : 28,
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      constraints: const BoxConstraints(maxWidth: 350),
      decoration: BoxDecoration(
        color: user ? const Color(0xFF007E69) : Colors.white,
        border: user ? null : Border.all(color: const Color(0xFFE5EDE9)),
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(20),
          topRight: const Radius.circular(20),
          bottomLeft: Radius.circular(user ? 20 : 5),
          bottomRight: Radius.circular(user ? 5 : 20),
        ),
      ),
      child: Text(
        failed ? '$text\nNot answered' : text,
        style: TextStyle(
          color: user ? Colors.white : const Color(0xFF163E35),
          height: 1.4,
        ),
      ),
    ),
  );

  Widget _appointmentCard(Map appointment) => Card(
    child: Padding(
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Next appointment · from your account',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          Text('${appointment['department_name']}'),
          Text(
            '${appointment['appointment_date']} · ${appointment['appointment_time']}',
          ),
          Text('${appointment['appointment_status']}'),
          TextButton(
            onPressed: () => navigate('Appts'),
            child: const Text('View appointment'),
          ),
        ],
      ),
    ),
  );
}

class CompanionAvatar extends StatefulWidget {
  const CompanionAvatar({super.key, this.size = 40, this.thinking = false});
  final double size;
  final bool thinking;

  @override
  State<CompanionAvatar> createState() => _CompanionAvatarState();
}

class _CompanionAvatarState extends State<CompanionAvatar>
    with SingleTickerProviderStateMixin {
  late final AnimationController motion = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 4),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      motion.stop();
      motion.value = 0;
    } else if (!motion.isAnimating) {
      motion.repeat();
    }
  }

  @override
  void dispose() {
    motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    label: widget.thinking ? 'SQS companion is thinking' : 'SQS companion',
    image: true,
    child: RepaintBoundary(
      child: SizedBox.square(
        dimension: widget.size,
        child: AnimatedBuilder(
          animation: motion,
          builder: (context, _) => CustomPaint(
            painter: _CompanionPainter(motion.value, widget.thinking),
          ),
        ),
      ),
    ),
  );
}

class _CompanionPainter extends CustomPainter {
  const _CompanionPainter(this.phase, this.thinking);
  final double phase;
  final bool thinking;

  @override
  void paint(Canvas canvas, Size size) {
    // Paint in a normalized space so the same character works at every size.
    canvas.save();
    canvas.scale(size.shortestSide);
    final wave = math.sin(phase * math.pi * 2);
    final bounce = thinking ? math.sin(phase * math.pi * 4) : wave;
    canvas.drawOval(
      Rect.fromCenter(
        center: const Offset(.5, .93),
        width: .43 + .04 * wave,
        height: .045,
      ),
      Paint()
        ..color = const Color(0xFF164D3D).withValues(alpha: .15)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .025),
    );
    canvas.translate(.5, .48 + .025 * bounce);
    canvas.rotate(.045 * wave);
    // The body itself breathes and squashes, independently of the float.
    canvas.scale(1 + .035 * bounce, 1 - .035 * bounce);
    final body = Path()
      ..moveTo(0, -.36)
      ..cubicTo(-.26, -.36, -.29, -.13, -.27, .05)
      ..cubicTo(-.26, .16, -.34, .28, -.24, .33)
      ..cubicTo(-.16, .38, -.07, .31, 0, .34)
      ..cubicTo(.09, .38, .25, .38, .28, .27)
      ..cubicTo(.30, .18, .25, .11, .27, -.03)
      ..cubicTo(.30, -.23, .22, -.36, 0, -.36)
      ..close();
    final bodyPaint = Paint()
      ..shader = const RadialGradient(
        center: Alignment(-.65, -.8),
        radius: 1.5,
        colors: [
          Color(0xFFE0FFF0),
          Color(0xFF77DDB4),
          Color(0xFF00A88B),
          Color(0xFF007B69),
        ],
        stops: [0, .35, .72, 1],
      ).createShader(const Rect.fromLTWH(-.3, -.36, .6, .74));
    // Little flipper arms; one waves, or lifts toward the cheek while thinking.
    for (final side in [-1.0, 1.0]) {
      canvas.save();
      canvas.translate(side * .25, .065);
      canvas.rotate(side * (thinking ? -.85 + .12 * bounce : .25 + .35 * wave));
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * .065, .025),
          width: .17,
          height: .10,
        ),
        Paint()..color = const Color(0xFF54CDA6),
      );
      canvas.restore();
    }
    canvas.drawPath(body, bodyPaint);
    canvas.drawPath(
      body,
      Paint()
        ..color = const Color(0xFFECFFF5).withValues(alpha: .6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = .009,
    );
    // Soft highlight and mint cheeks give the body a rounded, jelly-like finish.
    canvas.drawOval(
      const Rect.fromLTWH(-.19, -.29, .13, .065),
      Paint()
        ..color = Colors.white.withValues(alpha: .35)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, .02),
    );
    for (final side in [-1.0, 1.0]) {
      canvas.drawOval(
        Rect.fromCenter(
          center: Offset(side * .155, .02),
          width: .065,
          height: .035,
        ),
        Paint()..color = const Color(0xFFE0FFF0).withValues(alpha: .55),
      );
    }
    final blink = (1 - (phase - .78).abs() / .035).clamp(0.0, 1.0);
    final gaze = thinking ? .02 * math.sin(phase * math.pi * 4) : .008 * wave;
    for (final side in [-1.0, 1.0]) {
      final eye = Rect.fromCenter(
        center: Offset(side * .087 + gaze, -.055),
        width: .052,
        height: .09 * (1 - .88 * blink),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(eye, const Radius.circular(.03)),
        Paint()..color = const Color(0xFF163E35),
      );
      if (blink < .5) {
        canvas.drawCircle(
          Offset(side * .087 + gaze + .008, -.075),
          .009,
          Paint()..color = Colors.white,
        );
      }
    }
    final mouthPaint = Paint()
      ..color = const Color(0xFF163E35)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = .015;
    if (thinking) {
      canvas.drawCircle(const Offset(.015, .04), .018, mouthPaint);
    } else {
      canvas.drawArc(
        const Rect.fromLTWH(-.04, .005, .08, .06),
        0,
        math.pi,
        false,
        mouthPaint,
      );
    }
    // A tiny clinic cross ties the companion to SQS.
    final badge = Paint()
      ..color = const Color(0xFFECFFF5).withValues(alpha: .85);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-.012, .17, .024, .085),
        const Radius.circular(.006),
      ),
      badge,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        const Rect.fromLTWH(-.042, .20, .084, .024),
        const Radius.circular(.006),
      ),
      badge,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(_CompanionPainter oldDelegate) =>
      phase != oldDelegate.phase || thinking != oldDelegate.thinking;
}
