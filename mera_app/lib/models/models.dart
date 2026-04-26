// ── Contact Model ─────────────────────────────────────────────────────────────
class Contact {
  final String id;
  String name;
  String phone;
  String email;
  String note;

  Contact({
    required this.id,
    required this.name,
    required this.phone,
    this.email = '',
    this.note = '',
  });

  factory Contact.fromJson(Map<String, dynamic> j) => Contact(
        id: j['id'] ?? '',
        name: j['name'] ?? '',
        phone: j['phone'] ?? '',
        email: j['email'] ?? '',
        note: j['note'] ?? '',
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'name': name, 'phone': phone, 'email': email, 'note': note};
}

// ── Event Model ───────────────────────────────────────────────────────────────
class CalEvent {
  final String id;
  String title;
  String date;   // yyyy-MM-dd
  String time;   // HH:mm
  String note;
  bool notify;

  CalEvent({
    required this.id,
    required this.title,
    required this.date,
    this.time = '',
    this.note = '',
    this.notify = false,
  });

  factory CalEvent.fromJson(Map<String, dynamic> j) => CalEvent(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        date: j['date'] ?? '',
        time: j['time'] ?? '',
        note: j['note'] ?? '',
        notify: j['notify'] ?? false,
      );

  Map<String, dynamic> toJson() => {
        'id': id, 'title': title, 'date': date,
        'time': time, 'note': note, 'notify': notify,
      };
}

// ── Photo Model ───────────────────────────────────────────────────────────────
class Photo {
  final String id;
  String path;
  String name;
  int addedAt;

  Photo({
    required this.id,
    required this.path,
    required this.name,
    required this.addedAt,
  });

  factory Photo.fromJson(Map<String, dynamic> j) => Photo(
        id: j['id'] ?? '',
        path: j['path'] ?? '',
        name: j['name'] ?? '',
        addedAt: j['addedAt'] ?? 0,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'path': path, 'name': name, 'addedAt': addedAt};
}

// ── Book Model ────────────────────────────────────────────────────────────────
class Book {
  final String id;
  String title;
  String body;
  int updatedAt;

  Book({
    required this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
  });

  int get wordCount => body.trim().isEmpty
      ? 0
      : body.trim().split(RegExp(r'\s+')).length;

  factory Book.fromJson(Map<String, dynamic> j) => Book(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        updatedAt: j['updatedAt'] ?? 0,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'body': body, 'updatedAt': updatedAt};
}

// ── Note Model ────────────────────────────────────────────────────────────────
class Note {
  final String id;
  String title;
  String body;
  int updatedAt;

  Note({
    required this.id,
    required this.title,
    this.body = '',
    required this.updatedAt,
  });

  factory Note.fromJson(Map<String, dynamic> j) => Note(
        id: j['id'] ?? '',
        title: j['title'] ?? '',
        body: j['body'] ?? '',
        updatedAt: j['updatedAt'] ?? 0,
      );

  Map<String, dynamic> toJson() =>
      {'id': id, 'title': title, 'body': body, 'updatedAt': updatedAt};
}

// ── App Settings ──────────────────────────────────────────────────────────────
class AppSettings {
  String name;
  String pin;
  bool pinSet;
  int pinFails;
  int lockUntil;

  AppSettings({
    this.name = 'Aap',
    this.pin = '',
    this.pinSet = false,
    this.pinFails = 0,
    this.lockUntil = 0,
  });

  factory AppSettings.fromJson(Map<String, dynamic> j) => AppSettings(
        name: j['name'] ?? 'Aap',
        pin: j['pin'] ?? '',
        pinSet: j['pinSet'] ?? false,
        pinFails: j['pinFails'] ?? 0,
        lockUntil: j['lockUntil'] ?? 0,
      );

  Map<String, dynamic> toJson() => {
        'name': name, 'pin': pin, 'pinSet': pinSet,
        'pinFails': pinFails, 'lockUntil': lockUntil,
      };
}
