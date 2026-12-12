import 'dart:typed_data';

import 'package:flutter/foundation.dart';

class Req {
  Req(this.id, this.category, this.title, this.body, this.date, {this.status = 'Хүлээн авсан', this.image});
  final int id;
  final String category, title, body, date;
  final Uint8List? image;
  String status;
  bool get done => status == 'Дууссан';
}

/// Аппын бүх өгөгдөл (санах ойд). Өөрчлөхдөө app.update(...) дуудна.
class AppState extends ChangeNotifier {
  static const demoPhone = '99112233';
  static const demoPass = '1234';

  bool loggedIn = false;
  bool paid = false;
  bool noticesRead = false;
  int? vote;
  int nextId = 242;
  String name = 'Бат-Эрдэнэ Ганболд';
  final family = <String>[];
  final settings = <String, bool>{'Төлбөрийн сануулга': true, 'Хүсэлтийн явц': true, 'Шинэ зарлал': true};
  final requests = <Req>[
    Req(241, 'Цахилгаан', 'Орцны гэрэл асахгүй байна', '2-р давхрын шатны хэсгийн гэрэл 2 хоног асахгүй байна.', 'Өнөөдөр 09:32', status: 'Засаж байна'),
    Req(238, 'Сантехник', 'Подвалд ус алдаж байна', '1-р орцны подвалын хаалганы ойролцоо ус гоожсон.', 'Өчигдөр 18:14'),
  ];

  Req? get latest {
    for (final r in requests) {
      if (!r.done) return r;
    }
    return null;
  }

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  bool login(String phone, String pass) {
    if (phone != demoPhone || pass != demoPass) return false;
    update(() => loggedIn = true);
    return true;
  }
}

final app = AppState();
