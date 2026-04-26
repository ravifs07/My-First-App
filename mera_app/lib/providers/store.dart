import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/models.dart';

class Store {
  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // ── Generic helpers ────────────────────────────────────────────────────────
  static List<Map<String, dynamic>> _getList(String key) {
    try {
      final raw = _prefs?.getString(key);
      if (raw == null) return [];
      return List<Map<String, dynamic>>.from(jsonDecode(raw));
    } catch (_) {
      return [];
    }
  }

  static Future<void> _setList(String key, List<dynamic> list) async {
    await _prefs?.setString(key, jsonEncode(list));
  }

  static Map<String, dynamic> _getMap(String key, Map<String, dynamic> def) {
    try {
      final raw = _prefs?.getString(key);
      if (raw == null) return def;
      return Map<String, dynamic>.from(jsonDecode(raw));
    } catch (_) {
      return def;
    }
  }

  static Future<void> _setMap(String key, Map<String, dynamic> val) async {
    await _prefs?.setString(key, jsonEncode(val));
  }

  // ── Contacts ───────────────────────────────────────────────────────────────
  static List<Contact> getContacts() =>
      _getList('ma_contacts').map((j) => Contact.fromJson(j)).toList();

  static Future<void> saveContacts(List<Contact> list) =>
      _setList('ma_contacts', list.map((c) => c.toJson()).toList());

  // ── Events ────────────────────────────────────────────────────────────────
  static List<CalEvent> getEvents() =>
      _getList('ma_events').map((j) => CalEvent.fromJson(j)).toList();

  static Future<void> saveEvents(List<CalEvent> list) =>
      _setList('ma_events', list.map((e) => e.toJson()).toList());

  // ── Photos ────────────────────────────────────────────────────────────────
  static List<Photo> getPhotos() =>
      _getList('ma_photos').map((j) => Photo.fromJson(j)).toList();

  static Future<void> savePhotos(List<Photo> list) =>
      _setList('ma_photos', list.map((p) => p.toJson()).toList());

  // ── Books ─────────────────────────────────────────────────────────────────
  static List<Book> getBooks() =>
      _getList('ma_books').map((j) => Book.fromJson(j)).toList();

  static Future<void> saveBooks(List<Book> list) =>
      _setList('ma_books', list.map((b) => b.toJson()).toList());

  // ── Notes ─────────────────────────────────────────────────────────────────
  static List<Note> getNotes() =>
      _getList('ma_notes').map((j) => Note.fromJson(j)).toList();

  static Future<void> saveNotes(List<Note> list) =>
      _setList('ma_notes', list.map((n) => n.toJson()).toList());

  // ── Settings ──────────────────────────────────────────────────────────────
  static AppSettings getSettings() =>
      AppSettings.fromJson(_getMap('ma_settings', {}));

  static Future<void> saveSettings(AppSettings s) =>
      _setMap('ma_settings', s.toJson());
}
