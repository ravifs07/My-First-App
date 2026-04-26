import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../main.dart';
import '../providers/store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'package:uuid/uuid.dart';

class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key});

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<CalEvent> _events = [];
  late DateTime _viewing;
  late DateTime _selected;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _viewing = DateTime(now.year, now.month);
    _selected = now;
    _load();
  }

  void _load() => setState(() => _events = Store.getEvents());

  String _dateKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2,'0')}-${d.day.toString().padLeft(2,'0')}';

  List<CalEvent> _eventsOnDay(DateTime d) =>
      _events.where((e) => e.date == _dateKey(d)).toList();

  Future<void> _openEventForm() async {
    final titleC = TextEditingController();
    final noteC  = TextEditingController();
    DateTime? pickedDate = _selected;
    TimeOfDay? pickedTime;

    await showAppSheet(context, StatefulBuilder(builder: (ctx, ss) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text('Naya Event', style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        AppInput(label: 'Event ka Naam *', hint: 'Birthday, Meeting...', controller: titleC),
        // Date picker
        GestureDetector(
          onTap: () async {
            final d = await showDatePicker(ctx: ctx, initialDate: _selected,
              firstDate: DateTime(2020), lastDate: DateTime(2035),
              builder: (_, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppColors.accent)), child: child!));
            if (d != null) ss(() => pickedDate = d);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              const Icon(Icons.calendar_today, color: AppColors.accent, size: 18),
              const SizedBox(width: 10),
              Text(pickedDate == null ? 'Date chuno' : DateFormat('d MMM yyyy').format(pickedDate!),
                style: const TextStyle(fontSize: 14)),
            ]),
          ),
        ),
        // Time picker
        GestureDetector(
          onTap: () async {
            final t = await showTimePicker(context: ctx, initialTime: TimeOfDay.now(),
              builder: (_, child) => Theme(data: ThemeData.dark().copyWith(colorScheme: const ColorScheme.dark(primary: AppColors.accent)), child: child!));
            if (t != null) ss(() => pickedTime = t);
          },
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10), border: Border.all(color: AppColors.border)),
            child: Row(children: [
              const Icon(Icons.access_time, color: AppColors.accent, size: 18),
              const SizedBox(width: 10),
              Text(pickedTime == null ? 'Time chuno (optional)' : pickedTime!.format(ctx),
                style: const TextStyle(fontSize: 14)),
            ]),
          ),
        ),
        AppInput(label: 'Note', hint: 'Koi zaruri baat...', controller: noteC),
        PrimaryBtn(
          label: '💾 Save Karo',
          onTap: () async {
            if (titleC.text.trim().isEmpty) { showToast(ctx, 'Event ka naam daalo!'); return; }
            final ev = CalEvent(
              id: const Uuid().v4(),
              title: titleC.text.trim(),
              date: _dateKey(pickedDate ?? _selected),
              time: pickedTime == null ? '' : pickedTime!.format(ctx),
              note: noteC.text,
            );
            _events.add(ev);
            await Store.saveEvents(_events);
            if (mounted) { Navigator.pop(ctx); _load(); showToast(ctx, 'Event save ho gaya! 📅'); }
          },
        ),
      ],
    )));
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    final now = DateTime.now();
    final daysInMonth = DateUtils.getDaysInMonth(_viewing.year, _viewing.month);
    final firstWeekday = DateTime(_viewing.year, _viewing.month, 1).weekday % 7;
    final selEvts = _eventsOnDay(_selected);

    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 100),
          children: [
            const Text('📅 Calendar', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
            const SizedBox(height: 16),

            // Month navigation
            Row(children: [
              GestureDetector(onTap: () => setState(() => _viewing = DateTime(_viewing.year, _viewing.month - 1)),
                child: Container(width: 34, height: 34, decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.border)),
                  child: const Center(child: Icon(Icons.chevron_left, color: AppColors.text, size: 20)))),
              Expanded(child: Text(DateFormat('MMMM yyyy').format(_viewing),
                textAlign: TextAlign.center, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w800))),
              GestureDetector(onTap: () => setState(() => _viewing = DateTime(_viewing.year, _viewing.month + 1)),
                child: Container(width: 34, height: 34, decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.border)),
                  child: const Center(child: Icon(Icons.chevron_right, color: AppColors.text, size: 20)))),
            ]),
            const SizedBox(height: 14),

            // Day headers
            Row(children: ['Su','Mo','Tu','We','Th','Fr','Sa'].map((d) =>
              Expanded(child: Center(child: Text(d, style: const TextStyle(fontSize: 11, color: AppColors.muted, fontWeight: FontWeight.w700))))).toList()),
            const SizedBox(height: 6),

            // Calendar grid
            GridView.builder(
              shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: 7, childAspectRatio: 1),
              itemCount: firstWeekday + daysInMonth,
              itemBuilder: (_, i) {
                if (i < firstWeekday) return const SizedBox();
                final day = i - firstWeekday + 1;
                final d = DateTime(_viewing.year, _viewing.month, day);
                final isToday = d.year == now.year && d.month == now.month && d.day == now.day;
                final isSel = d.year == _selected.year && d.month == _selected.month && d.day == _selected.day;
                final hasEv = _eventsOnDay(d).isNotEmpty;

                return GestureDetector(
                  onTap: () => setState(() => _selected = d),
                  child: Stack(alignment: Alignment.center, children: [
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      margin: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        color: isToday ? AppColors.accent2 : isSel ? AppColors.accent.withOpacity(0.1) : Colors.transparent,
                        borderRadius: BorderRadius.circular(9),
                        border: isSel && !isToday ? Border.all(color: AppColors.accent, width: 1.5) : null,
                      ),
                      child: Center(child: Text('$day', style: TextStyle(
                        fontSize: 13, fontWeight: isToday ? FontWeight.w800 : FontWeight.w500,
                        color: isToday ? Colors.white : AppColors.text,
                      ))),
                    ),
                    if (hasEv) Positioned(bottom: 4, child: Container(width: 4, height: 4, decoration: BoxDecoration(color: AppColors.gold, shape: BoxShape.circle))),
                  ]),
                );
              },
            ),
            const SizedBox(height: 16),

            // Selected day events
            Text('${_selected.day} ${DateFormat('MMMM').format(_selected)} ke Events',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: AppColors.muted, letterSpacing: 0.5)),
            const SizedBox(height: 10),

            if (selEvts.isEmpty)
              const Padding(padding: EdgeInsets.symmetric(vertical: 8),
                child: Text('Is din koi event nahi', style: TextStyle(color: AppColors.muted, fontSize: 13)))
            else
              ...selEvts.map((e) => AppCard(child: Row(children: [
                const SizedBox(width: 2),
                Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(e.title, style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
                  if (e.note.isNotEmpty) Text(e.note, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
                ]),
                const Spacer(),
                if (e.time.isNotEmpty) Text(e.time, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                const SizedBox(width: 8),
                GestureDetector(onTap: () async {
                  _events.removeWhere((x) => x.id == e.id);
                  await Store.saveEvents(_events);
                  _load();
                }, child: const Icon(Icons.delete_outline, color: AppColors.muted, size: 20)),
              ]))),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _openEventForm,
        backgroundColor: AppColors.accent2,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
