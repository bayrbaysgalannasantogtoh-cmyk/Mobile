import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

String today() {
  final d = DateTime.now();
  return '${d.year}.${'${d.month}'.padLeft(2, '0')}.${'${d.day}'.padLeft(2, '0')}';
}

class Req {
  Req(this.id, this.category, this.title, this.body, this.date, {this.status = 'Хүлээн авсан', this.image});
  final int id;
  final String category, title, body, date;
  final Uint8List? image;
  String status;
  bool get done => status == 'Дууссан';

  List<dynamic> toJson() => [id, category, title, body, date, status, image == null ? null : base64Encode(image!)];
  static Req from(dynamic j) =>
      Req(j[0], j[1], j[2], j[3], j[4], status: j[5], image: j[6] == null ? null : base64Decode(j[6]));
}

/// Өгөгдөл утсанд хадгалагдана. Өөрчлөхдөө app.update(...) дуудна.
class AppState extends ChangeNotifier {
  static const demoPhone = '99112233';
  static const demoPass = '1234';

  late SharedPreferences _prefs;
  Map<String, dynamic> _users = {};
  String? phone;
  List<Req> requests = [];

  static const adminPhone = '99000000';
  List<dynamic> notices = [];
  bool get isAdmin => phone == adminPhone;
  Iterable<MapEntry<String, dynamic>> get households => _users.entries.where((e) => e.key != adminPhone);

  void publish(List<String> notice) => update(() {
        notices.insert(0, notice);
        for (final h in households) {
          h.value['read'] = false;
        }
      });

  bool get loggedIn => phone != null;
  Map<String, dynamic> get u => _users[phone] as Map<String, dynamic>;
  String get name => u['name'];
  set name(String v) => u['name'] = v;
  String get building => u['building'];
  String get door => u['door'];
  List<dynamic> get family => u['family'];
  Map<String, dynamic> get settings => u['settings'];
  Map<String, dynamic>? get paidInfo => u['paid'];
  bool get paid => paidInfo != null;
  int? get vote => u['vote'];
  set vote(int? v) => u['vote'] = v;
  bool get noticesRead => u['read'] == true;
  set noticesRead(bool v) => u['read'] = v;
  int get nextId => u['next'];
  set nextId(int v) => u['next'] = v;

  Req? get latest {
    for (final r in requests) {
      if (!r.done) return r;
    }
    return null;
  }

  String _hash(String p, String pw) => sha256.convert(utf8.encode('$p:$pw')).toString();

  Map<String, dynamic> _new(String name, String building, String door, String pass) => {
        'name': name, 'building': building, 'door': door, 'pass': pass, 'email': '', 'car': '', 'next': 242,
        'family': <dynamic>[], 'requests': <dynamic>[],
        'settings': <String, dynamic>{'Төлбөрийн сануулга': true, 'Хүсэлтийн явц': true, 'Шинэ зарлал': true},
      };

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    _users = jsonDecode(_prefs.getString('users') ?? '{}');
    if (!_users.containsKey(demoPhone)) {
      _users[demoPhone] = _new('Бат-Эрдэнэ Ганболд', '12', '42', _hash(demoPhone, demoPass))
        ..['requests'] = [
          Req(241, 'Цахилгаан', 'Орцны гэрэл асахгүй байна', '2-р давхрын шатны гэрэл 2 хоног асахгүй байна.', '2026.04.19', status: 'Засаж байна').toJson(),
          Req(238, 'Сантехник', 'Подвалд ус алдаж байна', '1-р орцны подвалд ус гоожсон.', '2026.04.18').toJson(),
        ];
    }
    _users[adminPhone] ??= _new('СӨХ админ', '-', '-', _hash(adminPhone, 'admin1234'));
    final saved = _prefs.getString('notices');
    notices = saved != null
        ? jsonDecode(saved)
        : [
            ['ЧУХАЛ', 'Халуун ус түр хязгаарлана', '4-р сарын 20-ны 10:00–16:00 цагт засвартай.', '2026.04.18'],
            ['МЭДЭЭЛЭЛ', 'Их цэвэрлэгээний өдөрлөг', 'Энэ Бямба гарагт гадна талбайн цэвэрлэгээтэй.', '2026.04.16'],
            ['САНУУЛГА', 'Зогсоолын шугам', 'Тэмдэглэгээтэй хэсэгт машинаа байршуулахгүй байна уу.', '2026.04.14'],
          ];
    final session = _prefs.getString('session');
    if (session != null && _users.containsKey(session)) _load(session);
  }

  void _load(String p) {
    phone = p;
    requests = [for (final j in u['requests']) Req.from(j)];
  }

  void _save() {
    if (loggedIn) u['requests'] = [for (final r in requests) r.toJson()];
    _prefs.setString('users', jsonEncode(_users));
    _prefs.setString('notices', jsonEncode(notices));
  }

  void update(VoidCallback change) {
    change();
    _save();
    notifyListeners();
  }

  bool login(String p, String pw) {
    if (_users[p]?['pass'] != _hash(p, pw)) return false;
    _load(p);
    _prefs.setString('session', p);
    notifyListeners();
    return true;
  }

  String? register(String p, String pw, String name, String building, String door) {
    if (_users.containsKey(p)) return 'Энэ дугаар бүртгэлтэй байна';
    _users[p] = _new(name, building, door, _hash(p, pw));
    _prefs.setString('users', jsonEncode(_users));
    login(p, pw);
    return null;
  }

  bool changePassword(String old, String next) {
    if (u['pass'] != _hash(phone!, old) || next.length < 4) return false;
    update(() => u['pass'] = _hash(phone!, next));
    return true;
  }

  /// Админ: айлын нууц үгийг туршилтын нууц үг болгож сэргээнэ.
  void resetPassword(String p) => update(() => _users[p]['pass'] = _hash(p, demoPass));

  /// Админ: айлыг бүх мэдээлэлтэй нь устгана.
  void removeHousehold(String p) => update(() => _users.remove(p));

  void logout() {
    phone = null;
    requests = [];
    _prefs.remove('session');
    notifyListeners();
  }
}

final app = AppState();
