import 'package:flutter/material.dart';
import '../main.dart';
import '../providers/store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'contacts_screen.dart';
import 'calendar_screen.dart';
import 'gallery_screen.dart';
import 'books_screen.dart';
import 'notes_screen.dart';
import 'lock_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  int _currentIndex = 0;
  late AppSettings _settings;
  DateTime _lastActive = DateTime.now();

  final List<Widget> _screens = const [
    _HomeTab(),
    ContactsScreen(),
    CalendarScreen(),
    GalleryScreen(),
    BooksScreen(),
    NotesScreen(),
  ];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _settings = Store.getSettings();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused || state == AppLifecycleState.inactive) {
      _lastActive = DateTime.now();
    } else if (state == AppLifecycleState.resumed) {
      final gap = DateTime.now().difference(_lastActive).inSeconds;
      if (gap > 30 && _settings.pinSet) {
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (_) => const LockScreen()),
          (r) => false,
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: IndexedStack(index: _currentIndex, children: _screens),
      bottomNavigationBar: _buildNav(),
    );
  }

  Widget _buildNav() {
    final items = [
      (Icons.home_rounded,     Icons.home_outlined,      'Home'),
      (Icons.contacts_rounded, Icons.contacts_outlined,   'Contacts'),
      (Icons.calendar_month,   Icons.calendar_month_outlined, 'Calendar'),
      (Icons.photo_library_rounded, Icons.photo_library_outlined, 'Gallery'),
      (Icons.menu_book_rounded, Icons.menu_book_outlined, 'Kitab'),
      (Icons.lock_rounded,     Icons.lock_outlined,      'Notes'),
    ];

    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF12121F),
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: List.generate(items.length, (i) {
              final active = _currentIndex == i;
              final item = items[i];
              return Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _currentIndex = i),
                  behavior: HitTestBehavior.opaque,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        active ? item.$1 : item.$2,
                        color: active ? AppColors.accent : AppColors.muted,
                        size: 22,
                      ),
                      const SizedBox(height: 3),
                      Text(
                        item.$3,
                        style: TextStyle(
                          fontSize: 9, fontWeight: FontWeight.w600,
                          color: active ? AppColors.accent : AppColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// ── Home Tab ──────────────────────────────────────────────────────────────────
class _HomeTab extends StatefulWidget {
  const _HomeTab();

  @override
  State<_HomeTab> createState() => _HomeTabState();
}

class _HomeTabState extends State<_HomeTab> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  AppSettings get settings => Store.getSettings();

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final contacts = Store.getContacts();
    final events = Store.getEvents();
    final photos = Store.getPhotos();
    final books = Store.getBooks();
    final notes = Store.getNotes();
    final now = DateTime.now();
    final todayStr = '${now.year}-${now.month.toString().padLeft(2,'0')}-${now.day.toString().padLeft(2,'0')}';
    final todayEvts = events.where((e) => e.date == todayStr).toList();

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: RefreshIndicator(
          color: AppColors.accent,
          onRefresh: () async => setState(() {}),
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              // Greeting
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        RichText(
                          text: TextSpan(
                            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900, fontFamily: 'Poppins'),
                            children: [
                              const TextSpan(text: 'Namaste, ', style: TextStyle(color: AppColors.text)),
                              TextSpan(text: settings.name, style: const TextStyle(color: AppColors.accent)),
                              const TextSpan(text: ' 👋', style: TextStyle(color: AppColors.text)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(_todayString(now), style: const TextStyle(fontSize: 13, color: AppColors.muted)),
                      ],
                    ),
                  ),
                  // PIN change button
                  GestureDetector(
                    onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const LockScreen(isChangingPin: true))),
                    child: Container(
                      width: 36, height: 36,
                      decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.border)),
                      child: const Center(child: Text('🔑', style: TextStyle(fontSize: 16))),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),

              // Tiles grid
              GridView.count(
                crossAxisCount: 2, crossAxisSpacing: 12, mainAxisSpacing: 12,
                shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
                childAspectRatio: 1.4,
                children: [
                  _tile('📞', 'Contacts', '${contacts.length} log', const Color(0xFF60A5FA), 1, context),
                  _tile('📅', 'Calendar', '${events.length} events', AppColors.accent, 2, context),
                  _tile('🖼️', 'Gallery', '${photos.length} photos', AppColors.gold, 3, context),
                  _tile('📖', 'Meri Kitab', '${books.length} books', AppColors.green, 4, context),
                ],
              ),
              const SizedBox(height: 16),

              // Today's events
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const SectionLabel('Aaj ke Events'),
                    if (todayEvts.isEmpty)
                      const Text('Aaj koi event nahi', style: TextStyle(color: AppColors.muted, fontSize: 13))
                    else
                      ...todayEvts.map((e) => _eventRow(e)),
                  ],
                ),
              ),
              const SizedBox(height: 12),

              // Notes tile
              GestureDetector(
                onTap: () {
                  final hs = context.findAncestorStateOfType<_HomeScreenState>();
                  hs?.setState(() => hs._currentIndex = 5);
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
                  child: Row(
                    children: [
                      Container(width: 44, height: 44, decoration: BoxDecoration(color: AppColors.accent.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
                        child: const Center(child: Text('🔒', style: TextStyle(fontSize: 22)))),
                      const SizedBox(width: 12),
                      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        const Text('Private Notes', style: TextStyle(fontWeight: FontWeight.w700, fontSize: 14)),
                        Text('${notes.length} notes', style: const TextStyle(color: AppColors.muted, fontSize: 12)),
                      ]),
                      const Spacer(),
                      const Icon(Icons.chevron_right, color: AppColors.muted),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _tile(String emoji, String name, String sub, Color color, int navIndex, BuildContext context) {
    return GestureDetector(
      onTap: () {
        final hs = context.findAncestorStateOfType<_HomeScreenState>();
        hs?.setState(() => hs._currentIndex = navIndex);
      },
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(14), border: Border.all(color: AppColors.border)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Container(width: 44, height: 44, decoration: BoxDecoration(color: color.withOpacity(0.12), borderRadius: BorderRadius.circular(14)),
            child: Center(child: Text(emoji, style: const TextStyle(fontSize: 22)))),
          const Spacer(),
          Text(name, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 13)),
          Text(sub, style: const TextStyle(color: AppColors.muted, fontSize: 11)),
        ]),
      ),
    );
  }

  Widget _eventRow(CalEvent e) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(children: [
        Container(width: 7, height: 7, decoration: BoxDecoration(color: AppColors.accent, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Text(e.time.isEmpty ? '--' : e.time, style: const TextStyle(color: AppColors.muted, fontSize: 12), softWrap: false),
        const SizedBox(width: 10),
        Expanded(child: Text(e.title, style: const TextStyle(fontSize: 14))),
      ]),
    );
  }

  String _todayString(DateTime d) {
    const days = ['Ravivar','Somvar','Mangalvar','Budhvar','Guruvar','Shukravar','Shanivar'];
    const months = ['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
    return '${days[d.weekday % 7]}, ${d.day} ${months[d.month - 1]} ${d.year}';
  }
}
