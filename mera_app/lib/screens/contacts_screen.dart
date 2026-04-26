import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart' show launchUrl, Uri;
import '../main.dart';
import '../providers/store.dart';
import '../models/models.dart';
import '../widgets/common.dart';
import 'package:uuid/uuid.dart';

class ContactsScreen extends StatefulWidget {
  const ContactsScreen({super.key});

  @override
  State<ContactsScreen> createState() => _ContactsScreenState();
}

class _ContactsScreenState extends State<ContactsScreen> with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  List<Contact> _contacts = [];
  String _query = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  void _load() => setState(() => _contacts = Store.getContacts());

  List<Contact> get _filtered {
    final q = _query.toLowerCase();
    final list = q.isEmpty ? _contacts : _contacts.where((c) => c.name.toLowerCase().contains(q) || c.phone.contains(q)).toList();
    list.sort((a, b) => a.name.compareTo(b.name));
    return list;
  }

  Future<void> _openForm({Contact? contact}) async {
    final nameC = TextEditingController(text: contact?.name ?? '');
    final phoneC = TextEditingController(text: contact?.phone ?? '');
    final emailC = TextEditingController(text: contact?.email ?? '');
    final noteC  = TextEditingController(text: contact?.note ?? '');

    await showAppSheet(context, Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(contact == null ? 'Naya Contact' : 'Contact Edit Karo',
          style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        AppInput(label: 'Naam *', hint: 'Poora naam', controller: nameC),
        AppInput(label: 'Phone *', hint: '+91 XXXXX XXXXX', controller: phoneC, keyboardType: TextInputType.phone),
        AppInput(label: 'Email', hint: 'email@example.com', controller: emailC, keyboardType: TextInputType.emailAddress),
        AppInput(label: 'Note', hint: 'Kuch note karna ho...', controller: noteC),
        PrimaryBtn(
          label: '💾 Save Karo',
          onTap: () async {
            if (nameC.text.trim().isEmpty || phoneC.text.trim().isEmpty) {
              showToast(context, 'Naam aur phone zaroori hai!');
              return;
            }
            if (contact == null) {
              _contacts.add(Contact(
                id: const Uuid().v4(),
                name: nameC.text.trim(),
                phone: phoneC.text.trim(),
                email: emailC.text,
                note: noteC.text,
              ));
            } else {
              contact.name = nameC.text.trim();
              contact.phone = phoneC.text.trim();
              contact.email = emailC.text;
              contact.note = noteC.text;
            }
            await Store.saveContacts(_contacts);
            if (mounted) { Navigator.pop(context); _load(); showToast(context, 'Contact save ho gaya! ✅'); }
          },
        ),
      ],
    ));
  }

  Future<void> _viewContact(Contact c) async {
    await showAppSheet(context, StatefulBuilder(builder: (ctx, ss) => Column(
      children: [
        AvatarWidget(name: c.name, size: 72),
        const SizedBox(height: 10),
        Text(c.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800)),
        if (c.note.isNotEmpty) Text(c.note, style: const TextStyle(color: AppColors.muted, fontSize: 13)),
        const SizedBox(height: 16),
        // Quick actions
        Row(children: [
          _qaBtn('📞', 'Call', () => launchUrl(Uri(scheme: 'tel', path: c.phone))),
          const SizedBox(width: 8),
          _qaBtn('💬', 'SMS',  () => launchUrl(Uri(scheme: 'sms', path: c.phone))),
          const SizedBox(width: 8),
          _qaBtn('📧', 'Email', () { if (c.email.isNotEmpty) launchUrl(Uri(scheme: 'mailto', path: c.email)); }),
        ]),
        const SizedBox(height: 16),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(10)),
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('Phone Number', style: TextStyle(fontSize: 11, color: AppColors.muted)),
            const SizedBox(height: 3),
            Text(c.phone, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
          ]),
        ),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: GhostBtn(label: '✏️ Edit', onTap: () { Navigator.pop(ctx); _openForm(contact: c); })),
          const SizedBox(width: 10),
          Expanded(child: GhostBtn(label: '🗑 Delete', color: AppColors.red, onTap: () async {
            Navigator.pop(ctx);
            _contacts.removeWhere((x) => x.id == c.id);
            await Store.saveContacts(_contacts);
            _load();
          })),
        ]),
      ],
    )));
  }

  Widget _qaBtn(String emoji, String label, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(color: AppColors.bg, borderRadius: BorderRadius.circular(12), border: Border.all(color: AppColors.border)),
          child: Column(children: [
            Text(emoji, style: const TextStyle(fontSize: 20)),
            const SizedBox(height: 4),
            Text(label, style: const TextStyle(fontSize: 11, color: AppColors.muted)),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: SafeArea(
        child: Column(children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Row(children: [
              const Text('📞 Contacts', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800)),
              const Spacer(),
              Text('${_contacts.length} log', style: const TextStyle(color: AppColors.muted, fontSize: 13)),
            ]),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(color: AppColors.card, borderRadius: BorderRadius.circular(50), border: Border.all(color: AppColors.border)),
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(children: [
                const Icon(Icons.search, color: AppColors.muted, size: 18),
                const SizedBox(width: 8),
                Expanded(child: TextField(
                  onChanged: (v) => setState(() => _query = v),
                  style: const TextStyle(fontSize: 14),
                  decoration: const InputDecoration.collapsed(hintText: 'Naam ya number...', hintStyle: TextStyle(color: AppColors.muted)),
                )),
              ]),
            ),
          ),
          Expanded(child: _filtered.isEmpty
            ? const EmptyState(emoji: '📞', text: 'Koi contact nahi', sub: '+ se naya add karo')
            : ListView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemCount: _filtered.length,
                itemBuilder: (_, i) {
                  final c = _filtered[i];
                  return AppCard(
                    onTap: () => _viewContact(c),
                    child: Row(children: [
                      AvatarWidget(name: c.name),
                      const SizedBox(width: 12),
                      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(c.name, style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600)),
                        Text(c.phone, style: const TextStyle(fontSize: 12, color: AppColors.muted)),
                      ])),
                      const Icon(Icons.chevron_right, color: AppColors.muted, size: 18),
                    ]),
                  );
                },
              )),
        ]),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openForm(),
        backgroundColor: AppColors.accent2,
        child: const Icon(Icons.add, color: Colors.white, size: 28),
      ),
    );
  }
}
