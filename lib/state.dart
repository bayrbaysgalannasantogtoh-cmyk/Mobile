import 'dart:typed_data';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'supabase_config.dart';

SupabaseClient get db => Supabase.instance.client;

String _two(int n) => n.toString().padLeft(2, '0');
String fmtDate(DateTime d) => '${d.year}.${_two(d.month)}.${_two(d.day)}';

// ───────────────────────── Загварууд (хүснэгтийн мөр) ─────────────────────────

class Req {
  Req({
    required this.id,
    required this.userId,
    required this.category,
    required this.title,
    required this.body,
    required this.date,
    required this.status,
    this.imageUrl,
  });
  final int id;
  final String userId;
  final String category, title, body, date;
  final String? imageUrl;
  String status;
  bool get done => status == 'Дууссан';

  factory Req.fromRow(Map<String, dynamic> r) => Req(
        id: r['id'] as int,
        userId: r['user_id'] as String,
        category: r['category'] as String,
        title: r['title'] as String,
        body: r['body'] as String,
        date: fmtDate(DateTime.parse(r['created_at'] as String).toLocal()),
        status: r['status'] as String,
        imageUrl: r['image_url'] as String?,
      );
}

class Member {
  Member(this.id, this.name, this.relation);
  final int id;
  final String name, relation;
  String get label => relation.isEmpty ? name : '$name · $relation';
}

class Payment {
  Payment(this.id, this.period, this.amount, this.bank, this.txn, this.date);
  final int id, amount;
  final String period, bank, txn, date;

  factory Payment.fromRow(Map<String, dynamic> r) => Payment(
        r['id'] as int,
        r['period'] as String,
        r['amount'] as int,
        r['bank'] as String,
        r['txn'] as String,
        (r['paid_at'] as String).replaceAll('-', '.'),
      );
}

class Notice {
  Notice(this.id, this.category, this.title, this.body, this.at);
  final int id;
  final String category;
  String title, body;
  final DateTime at;
  bool get important => category == 'ЧУХАЛ';
  String get day => '${at.day}';
  String get monthLabel => '${at.month} САР';
  String get dateLabel => '${at.month}-р сарын ${at.day} · ${_two(at.hour)}:${_two(at.minute)}';

  factory Notice.fromRow(Map<String, dynamic> r) => Notice(
        r['id'] as int,
        r['category'] as String,
        r['title'] as String,
        r['body'] as String,
        DateTime.parse(r['created_at'] as String).toLocal(),
      );
}

/// Админ: бүртгэлтэй айл + энэ сарын төлбөр.
class Household {
  Household({required this.id, required this.phone, required this.name, required this.building, required this.door});
  final String id, phone, name, building, door;
  Payment? payment;
  bool get paid => payment != null;
}

class PollOption {
  PollOption(this.id, this.label, this.votes);
  final int id, votes;
  final String label;
}

class AdminPoll {
  AdminPoll(this.id, this.title, this.ends, this.active, this.options);
  final int id;
  final String title;
  final DateTime? ends;
  final bool active;
  final List<PollOption> options;
}

// ───────────────────────── Апп-ын төлөв ─────────────────────────

/// Бүх өгөгдөл Supabase (PostgreSQL) дээр хадгалагдана.
/// Өөрчлөх метод бүр `Future<String?>` буцаана: null = амжилттай, эс бөгөөс алдааны мессеж.
class AppState extends ChangeNotifier {
  // Тооцооны сар = одоогийн сар, төлөх эцсийн өдөр = сарын 25
  static String get period => '${DateTime.now().year} оны ${DateTime.now().month}-р сар';
  static const dueDay = 25, remindDays = 14;
  DateTime get dueDate => DateTime(DateTime.now().year, DateTime.now().month, dueDay);
  int get daysLeft {
    final now = DateTime.now();
    return dueDate.difference(DateTime(now.year, now.month, now.day)).inDays;
  }

  String get dueLabel => daysLeft > 0 ? '$daysLeft хоног үлдлээ' : daysLeft == 0 ? 'Өнөөдөр эцсийн өдөр' : '${-daysLeft} хоног хэтэрсэн';
  bool get showReminder => !paid && settings['Төлбөрийн сануулга'] != false && daysLeft <= remindDays;
  static const amount = 128500;
  static const resetPass = '123456'; // админ нууц үг сэргээхэд өгөх нууц үг

  Map<String, dynamic>? _p; // profiles хүснэгтийн миний мөр
  List<Req> requests = [];
  List<Member> family = [];
  Map<String, bool> settings = {};
  List<Payment> payments = [];
  List<Notice> notices = [];

  // админы харах өгөгдөл
  List<Household> households = [];
  List<Req> allRequests = [];

  int? pollId;
  String pollTitle = '';
  DateTime? pollEnds;
  List<PollOption> pollOptions = [];
  int? myVoteOptionId;

  // ── getter-үүд ──
  bool get loggedIn => _p != null;
  String get uid => db.auth.currentUser!.id;
  String get phone => _p!['phone'] as String;
  String get name => _p!['name'] as String;
  String get building => _p!['building'] as String;
  String get door => _p!['door'] as String;
  String get email => (_p!['email'] ?? '') as String;
  String get car => (_p!['car'] ?? '') as String;
  String? get avatarUrl => _p!['avatar_url'] as String?;
  bool get isAdmin => _p?['is_admin'] == true;

  /// Хамгийн сүүлийн зарлалыг уншсан эсэх (profiles.notices_seen_at-тай харьцуулна)
  bool get noticesRead {
    if (_p == null || notices.isEmpty) return true;
    final raw = _p!['notices_seen_at'] as String?;
    if (raw == null) return false;
    return !notices.first.at.isAfter(DateTime.parse(raw));
  }

  Household? owner(Req r) {
    for (final h in households) {
      if (h.id == r.userId) return h;
    }
    return null;
  }

  Payment? get paidInfo {
    for (final p in payments) {
      if (p.period == period) return p;
    }
    return null;
  }

  bool get paid => paidInfo != null;

  Req? get latest {
    for (final r in requests) {
      if (!r.done) return r;
    }
    return null;
  }

  Notice? get latestNotice => notices.isEmpty ? null : notices.first;

  bool get voted => myVoteOptionId != null;
  int get pollTotal => pollOptions.fold(0, (a, o) => a + o.votes);
  String get pollTimeLeft {
    if (pollEnds == null) return '';
    final d = pollEnds!.difference(DateTime.now());
    if (d.isNegative) return 'Дууссан';
    return d.inDays >= 1 ? '${d.inDays} хоног үлдсэн' : '${d.inHours} цаг үлдсэн';
  }

  // ── туслах ──
  String _email(String phone) => '$phone@sokh.app'; // утасны дугаараар нэвтрэхийн тулд

  Future<String?> _guard(Future<void> Function() f) async {
    try {
      await f();
      return null;
    } on AuthException catch (e) {
      final m = e.message.toLowerCase();
      if (m.contains('invalid login')) return 'Утасны дугаар эсвэл нууц үг буруу байна';
      if (m.contains('already registered')) return 'Энэ дугаар бүртгэлтэй байна';
      return e.message;
    } on PostgrestException catch (e) {
      return e.message;
    } on StorageException catch (e) {
      return e.message;
    } catch (e) {
      return 'Холболтын алдаа: $e';
    }
  }

  // ── эхлүүлэлт ──
  Future<void> init() async {
    await Supabase.initialize(url: supabaseUrl, anonKey: supabaseAnonKey);
    if (db.auth.currentSession != null) {
      try {
        await _load();
      } catch (_) {
        await db.auth.signOut();
      }
    }
  }

  /// Нэвтэрсэн хэрэглэгчийн бүх өгөгдлийг DB-ээс уншина (RLS нь зөвхөн өөрийнхийг буцаана).
  Future<void> _load() async {
    final res = await Future.wait<dynamic>([
      db.from('profiles').select().eq('id', uid).single(),
      db.from('requests').select().eq('user_id', uid).order('created_at', ascending: false),
      db.from('family_members').select().order('id'),
      db.from('user_settings').select().order('key'),
      db.from('payments').select().eq('user_id', uid).order('paid_at', ascending: false).order('id', ascending: false),
      db.from('notices').select().order('created_at', ascending: false),
    ]);
    _p = Map<String, dynamic>.from(res[0] as Map);
    requests = [for (final r in res[1] as List) Req.fromRow(Map<String, dynamic>.from(r as Map))];
    family = [for (final r in res[2] as List) Member(r['id'] as int, r['name'] as String, (r['relation'] ?? '') as String)];
    settings = {for (final r in res[3] as List) r['key'] as String: r['value'] as bool};
    payments = [for (final r in res[4] as List) Payment.fromRow(Map<String, dynamic>.from(r as Map))];
    notices = [for (final r in res[5] as List) Notice.fromRow(Map<String, dynamic>.from(r as Map))];
    await _loadPoll();
    if (isAdmin) await _loadAdmin();
    notifyListeners();
  }

  Future<List<Notice>> _fetchNotices() async {
    final rows = await db.from('notices').select().order('created_at', ascending: false);
    return [for (final r in rows) Notice.fromRow(Map<String, dynamic>.from(r))];
  }

  Future<void> _loadAdmin() async {
    final res = await Future.wait<dynamic>([
      db.from('profiles').select().eq('is_admin', false).order('name'),
      db.from('requests').select().order('created_at', ascending: false),
      db.from('payments').select().eq('period', period),
    ]);
    households = [
      for (final r in res[0] as List)
        Household(
          id: r['id'] as String,
          phone: r['phone'] as String,
          name: r['name'] as String,
          building: r['building'] as String,
          door: r['door'] as String,
        )
    ];
    final paidBy = {
      for (final r in res[2] as List) r['user_id'] as String: Payment.fromRow(Map<String, dynamic>.from(r as Map)),
    };
    for (final h in households) {
      h.payment = paidBy[h.id];
    }
    allRequests = [for (final r in res[1] as List) Req.fromRow(Map<String, dynamic>.from(r as Map))];
  }

  /// Өгөгдлийг DB-ээс дахин уншина (админ шинэ хүсэлт, төлбөрийг харахад ашиглана).
  Future<String?> refresh() => _guard(_load);

  Future<void> _loadPoll() async {
    final poll = await db.from('polls').select().eq('is_active', true).order('id', ascending: false).limit(1).maybeSingle();
    if (poll == null) {
      pollId = null;
      pollOptions = [];
      myVoteOptionId = null;
      return;
    }
    final id = poll['id'] as int;
    pollId = id;
    pollTitle = poll['title'] as String;
    pollEnds = poll['ends_at'] == null ? null : DateTime.parse(poll['ends_at'] as String).toLocal();
    final rows = await db.rpc('get_poll_results', params: {'p_poll_id': id}) as List;
    pollOptions = [for (final r in rows) PollOption(r['option_id'] as int, r['label'] as String, (r['votes'] as num).toInt())];
    final mine = await db.from('poll_votes').select('option_id').eq('poll_id', id).maybeSingle();
    myVoteOptionId = mine?['option_id'] as int?;
  }

  // ── нэвтрэлт (Supabase Auth) ──
  Future<String?> login(String phone, String pw) => _guard(() async {
        await db.auth.signInWithPassword(email: _email(phone), password: pw);
        await _load();
      });

  Future<String?> register(String phone, String pw, String name, String building, String door) => _guard(() async {
        // ↓↓↓ шинээр нэмсэн 4 мөр ↓↓↓
        final taken = await db.rpc('unit_taken', params: {'p_building': building, 'p_door': door});
        if (taken == true) {
          throw const AuthException('Энэ байр, тоотод бүртгэл аль хэдийн үүссэн байна');
        }
        // ↑↑↑ энд хүртэл ↑↑↑
        final res = await db.auth.signUp(
          email: _email(phone),
          password: pw,
          // profiles мөрийг DB дахь trigger (handle_new_user) эдгээрээс автоматаар үүсгэнэ
          data: {'phone': phone, 'name': name, 'building': building, 'door': door},
        );
        if (res.session == null) {
          throw const AuthException(
              'Supabase дээр "Confirm email"-ийг унтраана уу (Authentication → Providers → Email).');
        }
        await _load();
      });

  Future<String?> changePassword(String old, String next) async {
    if (next.length < 6) return 'Шинэ нууц үг 6-аас доошгүй тэмдэгттэй байх ёстой.';
    try {
      await db.auth.signInWithPassword(email: _email(phone), password: old);
    } on AuthException {
      return 'Хуучин нууц үг буруу байна.';
    } catch (_) {
      return 'Холболтын алдаа.';
    }
    return _guard(() async {
      await db.auth.updateUser(UserAttributes(password: next));
    });
  }

  Future<void> logout() async {
    await db.auth.signOut();
    _p = null;
    requests = [];
    family = [];
    settings = {};
    payments = [];
    notices = [];
    households = [];
    allRequests = [];
    pollId = null;
    pollOptions = [];
    myVoteOptionId = null;
    notifyListeners();
  }

  // ── профайл ──
  Future<String?> updateProfile({
    required String name,
    required String email,
    required String building,
    required String door,
    required String car,
  }) =>
      _guard(() async {
        final v = {'name': name, 'email': email, 'building': building, 'door': door, 'car': car};
        await db.from('profiles').update(v).eq('id', uid);
        _p!.addAll(v);
        notifyListeners();
      });

  Future<String?> setAvatar(Uint8List bytes) => _guard(() async {
        final path = '$uid/avatar.jpg';
        await db.storage
            .from('avatars')
            .uploadBinary(path, bytes, fileOptions: const FileOptions(contentType: 'image/jpeg', upsert: true));
        // кэшээс зайлсхийхийн тулд хувилбарын дугаар залгана
        final url = '${db.storage.from('avatars').getPublicUrl(path)}?v=${DateTime.now().millisecondsSinceEpoch}';
        await db.from('profiles').update({'avatar_url': url}).eq('id', uid);
        _p!['avatar_url'] = url;
        notifyListeners();
      });

  Future<void> markNoticesRead() async {
    if (_p == null || notices.isEmpty || noticesRead) return;
    final ts = notices.first.at.toUtc().toIso8601String();
    _p!['notices_seen_at'] = ts;
    notifyListeners();
    try {
      await db.from('profiles').update({'notices_seen_at': ts}).eq('id', uid);
    } catch (_) {}
  }

  /// Мэдээ хуудас нээхэд: шинэ зарлалуудыг татаад уншсанд тооцно.
  Future<void> openNotices() async {
    try {
      notices = await _fetchNotices();
      notifyListeners();
    } catch (_) {}
    await markNoticesRead();
  }

  // ── засварын хүсэлт ──
  Future<String?> addRequest(String category, String title, String body, Uint8List? image) => _guard(() async {
        String? url;
        if (image != null) {
          final path = '$uid/${DateTime.now().millisecondsSinceEpoch}.jpg';
          await db.storage
              .from('request-images')
              .uploadBinary(path, image, fileOptions: const FileOptions(contentType: 'image/jpeg'));
          url = db.storage.from('request-images').getPublicUrl(path);
        }
        final row = await db
            .from('requests')
            .insert({'category': category, 'title': title, 'body': body, 'image_url': url})
            .select()
            .single();
        requests.insert(0, Req.fromRow(Map<String, dynamic>.from(row)));
        notifyListeners();
      });

  Future<String?> completeRequest(Req r) => _guard(() async {
        await db.from('requests').update({'status': 'Дууссан'}).eq('id', r.id);
        r.status = 'Дууссан';
        notifyListeners();
      });

  // ── гэр бүлийн гишүүд ──
  Future<String?> addMember(String name, String relation) => _guard(() async {
        final row = await db.from('family_members').insert({'name': name, 'relation': relation}).select().single();
        family.add(Member(row['id'] as int, row['name'] as String, (row['relation'] ?? '') as String));
        notifyListeners();
      });

  Future<String?> removeMember(Member m) => _guard(() async {
        await db.from('family_members').delete().eq('id', m.id);
        family.removeWhere((x) => x.id == m.id);
        notifyListeners();
      });

  // ── тохиргоо ──
  Future<String?> setSetting(String key, bool value) => _guard(() async {
        await db.from('user_settings').upsert({'user_id': uid, 'key': key, 'value': value});
        settings[key] = value;
        notifyListeners();
      });

  // ── төлбөр (ТУРШИЛТЫН) ──
  Future<String?> pay(String bank, String txn) => _guard(() async {
        final row = await db
            .from('payments')
            .insert({'period': period, 'amount': amount, 'bank': bank, 'txn': txn})
            .select()
            .single();
        payments.insert(0, Payment.fromRow(Map<String, dynamic>.from(row)));
        notifyListeners();
      });

  // ───────────────── АДМИН ─────────────────
  Future<String?> setRequestStatus(Req r, String status) => _guard(() async {
        await db.from('requests').update({'status': status}).eq('id', r.id);
        r.status = status;
        notifyListeners();
      });

  Future<String?> publishNotice(String category, String title, String body) => _guard(() async {
        final row = await db.from('notices').insert({'category': category, 'title': title, 'body': body}).select().single();
        notices.insert(0, Notice.fromRow(Map<String, dynamic>.from(row)));
        notifyListeners();
      });

  Future<String?> editNotice(Notice n, String title, String body) => _guard(() async {
        await db.from('notices').update({'title': title, 'body': body}).eq('id', n.id);
        n.title = title;
        n.body = body;
        notifyListeners();
      });

  Future<String?> deleteNotice(Notice n) => _guard(() async {
        await db.from('notices').delete().eq('id', n.id);
        notices.removeWhere((x) => x.id == n.id);
        notifyListeners();
      });

  Future<String?> markPaid(Household h) => _guard(() async {
        final row = await db
            .from('payments')
            .insert({
              'user_id': h.id,
              'period': period,
              'amount': amount,
              'bank': 'Бэлнээр',
              'txn': 'ADM-${DateTime.now().millisecondsSinceEpoch}-${h.phone}',
            })
            .select()
            .single();
        h.payment = Payment.fromRow(Map<String, dynamic>.from(row));
        notifyListeners();
      });

  Future<String?> unpay(Household h) => _guard(() async {
        await db.from('payments').delete().eq('user_id', h.id).eq('period', period);
        h.payment = null;
        notifyListeners();
      });

  /// Нууц үгийг auth.users дотор шууд солих тул DB талын SECURITY DEFINER функц ашиглана.
  Future<String?> resetPassword(Household h) => _guard(() async {
        await db.rpc('admin_reset_password', params: {'p_user': h.id});
      });

  Future<String?> removeHousehold(Household h) => _guard(() async {
        await db.rpc('admin_delete_user', params: {'p_user': h.id});
        households.removeWhere((x) => x.id == h.id);
        allRequests.removeWhere((r) => r.userId == h.id);
        notifyListeners();
      });

  // ── санал хураалт ──
  bool get pollEnded => pollEnds != null && pollEnds!.isBefore(DateTime.now());

  Future<String?> reloadPoll() => _guard(() async {
        await _loadPoll();
        notifyListeners();
      });

  Future<List<AdminPoll>> fetchPolls() async {
    final rows = await db.from('polls').select().order('id', ascending: false);
    final list = <AdminPoll>[];
    for (final p in rows) {
      final res = await db.rpc('get_poll_results', params: {'p_poll_id': p['id']}) as List;
      list.add(AdminPoll(
        p['id'] as int,
        p['title'] as String,
        p['ends_at'] == null ? null : DateTime.parse(p['ends_at'] as String).toLocal(),
        p['is_active'] as bool,
        [for (final r in res) PollOption(r['option_id'] as int, r['label'] as String, (r['votes'] as num).toInt())],
      ));
    }
    return list;
  }

  Future<String?> createPoll(String title, DateTime ends, List<String> options) => _guard(() async {
        await db.rpc('admin_create_poll',
            params: {'p_title': title, 'p_ends': ends.toUtc().toIso8601String(), 'p_options': options});
      });

  Future<String?> closePoll(int id) => _guard(() async {
        await db.from('polls').update({'is_active': false}).eq('id', id);
      });

  Future<String?> deletePoll(int id) => _guard(() async {
        await db.from('polls').delete().eq('id', id);
      });

  Future<String?> castVote(int optionId) => _guard(() async {
        await db.from('poll_votes').insert({'poll_id': pollId, 'option_id': optionId});
        await _loadPoll();
        notifyListeners();
      });
}

final app = AppState();