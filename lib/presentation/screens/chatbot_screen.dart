import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../core/config/app_colors.dart';
import '../../main.dart';

// ── Embedded knowledge base (no API required) ──────────────────────────────────

class _KnowledgeEntry {
  final List<String> keywords;
  final String reply;
  const _KnowledgeEntry(this.keywords, this.reply);
}

const _kb = [
  _KnowledgeEntry(['setup', 'set up', 'start', 'activate', 'connect'],
      'To set up your ORBIT bracelet: 1) Charge it fully. 2) Download the ORBIT app. 3) Create your account and enter your bracelet code. 4) The bracelet syncs automatically via Wi-Fi.'),
  _KnowledgeEntry(['battery', 'charge', 'charging', 'power'],
      'ORBIT uses a Li-Po rechargeable battery. A full charge takes ~2 hours and lasts up to 3 days. Use the ORBIT Charging Dock for fast wireless charging.'),
  _KnowledgeEntry(['sos', 'emergency', 'alert', 'panic', 'button'],
      'Press and hold the SOS button for 3 seconds to trigger an emergency alert. Your GPS location and heart rate are sent instantly to all your emergency contacts.'),
  _KnowledgeEntry(['gps', 'location', 'track', 'map'],
      'ORBIT uses the NEO-6M GPS module for real-time tracking. Location data is shared with your doctor and contacts during an SOS alert. Accuracy is within 2–5 meters outdoors.'),
  _KnowledgeEntry(['heart rate', 'bpm', 'pulse', 'heartbeat'],
      'ORBIT monitors heart rate using the MAX30102 sensor. Normal resting BPM is 60–100. Values outside 40–150 at rest trigger a warning. Live BPM is included in SOS alerts.'),
  _KnowledgeEntry(['qr', 'hospital', 'scan'],
      'Each ORBIT bracelet has a unique QR code. Hospital staff scan it to instantly view your blood type, allergies, medications, and emergency contacts — no login required.'),
  _KnowledgeEntry(['normal bpm', 'healthy heart', 'heart range'],
      'A healthy resting heart rate is 60–100 BPM. Athletes may have 40–60 BPM. Values below 40 or above 150 at rest should be evaluated by a doctor.'),
  _KnowledgeEntry(['emergency contact', 'add contact', 'notify'],
      'Go to Dashboard → Emergency Contacts to add up to 5 contacts. Each contact can receive email, SMS, and call notifications during an SOS event.'),
  _KnowledgeEntry(['medical profile', 'health profile', 'blood type', 'allergy', 'medication'],
      'Your Medical Profile stores blood type, allergies, medications, chronic diseases, and emergency contacts. Keep it updated for accurate emergency information.'),
  _KnowledgeEntry(['doctor', 'assigned doctor', 'physician'],
      'Your assigned doctor monitors your health data and sensor readings in real time. Select or update your doctor from the Profile settings.'),
  _KnowledgeEntry(['price', 'cost', 'buy', 'purchase', 'shop'],
      'ORBIT Bracelet: EGP 1,499 | Silicone Strap: EGP 199 | Leather Strap: EGP 349 | Extended Battery: EGP 299 | Charging Dock: EGP 249 | Family Bundle (3×): EGP 3,999.'),
  _KnowledgeEntry(['waterproof', 'water', 'shower', 'swim'],
      'ORBIT is splash-resistant (IPX4). It handles rain and sweat but should not be submerged or worn while swimming.'),
  _KnowledgeEntry(['hello', 'hi', 'hey', 'help', 'support'],
      'Hello! I\'m the ORBIT Assistant. I can help with device setup, heart rate, GPS, SOS alerts, medical profile, emergency contacts, and products. What do you need?'),
  _KnowledgeEntry(['reset', 'forgot password', 'password'],
      'To reset your password: tap "Forgot Password" on the login screen, enter your email, and follow the link sent to you (valid for 60 minutes).'),
  _KnowledgeEntry(['gsm', 'wifi', 'connection', 'offline', 'signal'],
      'ORBIT connects via Wi-Fi (ESP32) as primary. If Wi-Fi is unavailable, it falls back to GSM for emergency alerts — ensuring you\'re always covered.'),
];

String _findReply(String msg, bool isAr) {
  final lower = msg.toLowerCase();
  for (final entry in _kb) {
    if (entry.keywords.any((kw) => lower.contains(kw))) {
      return entry.reply;
    }
  }
  return isAr
      ? 'لم أفهم سؤالك. يمكنك السؤال عن: الإعداد، البطارية، تنبيهات SOS، تتبع GPS، معدل القلب، الملف الطبي، جهات الطوارئ، أو المنتجات.'
      : 'I\'m not sure about that. Try asking about: device setup, battery, SOS alerts, GPS, heart rate, medical profile, emergency contacts, or products.';
}

// ── Message model ────────────────────────────────────────────────────────────

class _Message {
  final String text;
  final bool isUser;
  final DateTime ts;
  _Message({required this.text, required this.isUser}) : ts = DateTime.now();
}

// ── Screen ───────────────────────────────────────────────────────────────────

class ChatbotScreen extends ConsumerStatefulWidget {
  const ChatbotScreen({super.key});

  @override
  ConsumerState<ChatbotScreen> createState() => _ChatbotScreenState();
}

class _ChatbotScreenState extends ConsumerState<ChatbotScreen> {
  final _messages = <_Message>[];
  final _ctrl = TextEditingController();
  final _scrollCtrl = ScrollController();
  bool _typing = false;

  final _quickReplies = const [
    'How to set up?',
    'How does SOS work?',
    'Battery life?',
    'Heart rate info',
    'Product prices',
  ];

  final _quickRepliesAr = const [
    'كيف أقوم بالإعداد؟',
    'كيف يعمل SOS؟',
    'عمر البطارية؟',
    'معدل ضربات القلب',
    'أسعار المنتجات',
  ];

  @override
  void initState() {
    super.initState();
    _messages.add(_Message(
      text: "Hello! I'm the ORBIT Assistant. How can I help you today?",
      isUser: false,
    ));
  }

  @override
  void dispose() {
    _ctrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }

  void _sendMessage(String text) {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;
    _ctrl.clear();
    final isAr = ref.read(languageProvider).languageCode == 'ar';

    setState(() {
      _messages.add(_Message(text: trimmed, isUser: true));
      _typing = true;
    });

    _scrollToBottom();

    Future.delayed(const Duration(milliseconds: 800), () {
      if (!mounted) return;
      final reply = _findReply(trimmed, isAr);
      setState(() {
        _messages.add(_Message(text: reply, isUser: false));
        _typing = false;
      });
      _scrollToBottom();
    });
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollCtrl.hasClients) {
        _scrollCtrl.animateTo(
          _scrollCtrl.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isAr = ref.watch(languageProvider).languageCode == 'ar';
    final bg = isDark ? AppColors.darkBackground : AppColors.lightBackground;
    final surface = isDark ? AppColors.darkSurface : AppColors.lightSurface;
    final textPrimary = isDark ? AppColors.darkForeground : AppColors.lightForeground;
    final inset = isDark ? AppColors.darkInset : AppColors.lightInset;

    final quickReplies = isAr ? _quickRepliesAr : _quickReplies;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        title: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [AppColors.crimson, AppColors.red800],
                ),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 20),
            ),
            const SizedBox(width: 10),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(isAr ? 'مساعد ORBIT' : 'ORBIT Assistant',
                    style: TextStyle(color: textPrimary, fontWeight: FontWeight.bold, fontSize: 15)),
                Text('Online', style: TextStyle(color: AppColors.green, fontSize: 11, fontWeight: FontWeight.w500)),
              ],
            ),
          ],
        ),
        iconTheme: IconThemeData(color: textPrimary),
      ),
      body: Column(
        children: [
          // Messages
          Expanded(
            child: ListView.builder(
              controller: _scrollCtrl,
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
              itemCount: _messages.length + (_typing ? 1 : 0),
              itemBuilder: (ctx, i) {
                if (_typing && i == _messages.length) {
                  return _TypingBubble(isDark: isDark, surface: surface);
                }
                final msg = _messages[i];
                return _MessageBubble(
                  message: msg,
                  isDark: isDark,
                  surface: surface,
                );
              },
            ),
          ),

          // Quick replies (only show when few messages)
          if (_messages.length <= 2)
            SizedBox(
              height: 44,
              child: ListView.builder(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 12),
                itemCount: quickReplies.length,
                itemBuilder: (_, i) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(quickReplies[i], style: const TextStyle(fontSize: 12, color: AppColors.crimson)),
                    backgroundColor: AppColors.crimson.withValues(alpha: 0.08),
                    side: BorderSide(color: AppColors.crimson.withValues(alpha: 0.35)),
                    onPressed: () => _sendMessage(quickReplies[i]),
                  ),
                ),
              ),
            ),

          const SizedBox(height: 4),

          // Input bar
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            decoration: BoxDecoration(
              color: surface,
              border: Border(top: BorderSide(color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.black.withValues(alpha: 0.08))),
            ),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _ctrl,
                    style: TextStyle(color: textPrimary, fontSize: 14),
                    textInputAction: TextInputAction.send,
                    onSubmitted: _sendMessage,
                    decoration: InputDecoration(
                      hintText: isAr ? 'اسألني أي شيء...' : 'Ask me anything about ORBIT...',
                      hintStyle: TextStyle(
                          color: isDark ? AppColors.darkForegroundFaint : AppColors.lightForegroundFaint,
                          fontSize: 13),
                      filled: true,
                      fillColor: inset,
                      border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(22),
                          borderSide: BorderSide.none),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                      isDense: true,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                GestureDetector(
                  onTap: () => _sendMessage(_ctrl.text),
                  child: Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(colors: [AppColors.crimson, AppColors.red800]),
                      borderRadius: BorderRadius.circular(14),
                      boxShadow: [BoxShadow(color: AppColors.crimson.withValues(alpha: 0.3), blurRadius: 8, offset: const Offset(0, 3))],
                    ),
                    child: const Icon(Icons.send_rounded, color: Colors.white, size: 20),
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

class _MessageBubble extends StatelessWidget {
  final _Message message;
  final bool isDark;
  final Color surface;

  const _MessageBubble({required this.message, required this.isDark, required this.surface});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        mainAxisAlignment: isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          if (!isUser) ...[
            Container(
              width: 30,
              height: 30,
              margin: const EdgeInsets.only(right: 8),
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(colors: [AppColors.crimson, AppColors.red800]),
              ),
              child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 16),
            ),
          ],
          Flexible(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                gradient: isUser
                    ? const LinearGradient(colors: [AppColors.crimson, AppColors.red800], begin: Alignment.topLeft, end: Alignment.bottomRight)
                    : null,
                color: isUser ? null : (isDark ? AppColors.darkSurface : AppColors.lightSurface),
                borderRadius: BorderRadius.only(
                  topLeft: const Radius.circular(16),
                  topRight: const Radius.circular(16),
                  bottomLeft: Radius.circular(isUser ? 16 : 4),
                  bottomRight: Radius.circular(isUser ? 4 : 16),
                ),
                border: isUser ? null : Border.all(color: isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: 0.06), blurRadius: 6, offset: const Offset(0, 2))],
              ),
              child: Text(
                message.text,
                style: TextStyle(
                  color: isUser ? Colors.white : (isDark ? AppColors.darkForeground : AppColors.lightForeground),
                  fontSize: 14,
                  height: 1.5,
                ),
              ),
            ).animate().fadeIn(duration: 250.ms).slideY(begin: 0.1, end: 0, duration: 250.ms),
          ),
        ],
      ),
    );
  }
}

class _TypingBubble extends StatefulWidget {
  final bool isDark;
  final Color surface;
  const _TypingBubble({required this.isDark, required this.surface});

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with TickerProviderStateMixin {
  late final List<AnimationController> _controllers;
  late final List<Animation<double>> _animations;

  @override
  void initState() {
    super.initState();
    _controllers = List.generate(3, (i) => AnimationController(vsync: this, duration: const Duration(milliseconds: 600))..repeat(reverse: true, period: Duration(milliseconds: 600 + i * 150)));
    _animations = _controllers.map((c) => CurvedAnimation(parent: c, curve: Curves.easeInOut)).toList();
  }

  @override
  void dispose() {
    for (final c in _controllers) { c.dispose(); }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Container(
            width: 30, height: 30,
            margin: const EdgeInsets.only(right: 8),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(colors: [AppColors.crimson, AppColors.red800]),
            ),
            child: const Icon(Icons.smart_toy_rounded, color: Colors.white, size: 16),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            decoration: BoxDecoration(
              color: widget.isDark ? AppColors.darkSurface : AppColors.lightSurface,
              borderRadius: const BorderRadius.only(topLeft: Radius.circular(16), topRight: Radius.circular(16), bottomLeft: Radius.circular(4), bottomRight: Radius.circular(16)),
              border: Border.all(color: widget.isDark ? Colors.white.withValues(alpha: 0.08) : Colors.black.withValues(alpha: 0.08)),
            ),
            child: Row(
              children: List.generate(3, (i) => AnimatedBuilder(
                animation: _animations[i],
                builder: (_, __) => Container(
                  margin: const EdgeInsets.symmetric(horizontal: 2),
                  width: 7, height: 7,
                  decoration: BoxDecoration(
                    color: AppColors.crimson.withValues(alpha: 0.4 + _animations[i].value * 0.6),
                    shape: BoxShape.circle,
                  ),
                  transform: Matrix4.translationValues(0, -4 * _animations[i].value, 0),
                ),
              )),
            ),
          ),
        ],
      ),
    );
  }
}
