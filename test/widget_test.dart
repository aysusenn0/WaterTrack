import 'package:flutter_test/flutter_test.dart';

import 'package:odev/data/app_database.dart';
import 'package:odev/data/water_dao.dart';
import 'package:odev/data/water_repository.dart';
import 'package:odev/viewmodel/water_view_model.dart';

/// ViewModel'deki doğrulama ve hesaplama kurallarının testleri.
/// Bu testler veritabanına dokunmaz, bu yüzden bilgisayarda direkt çalışır:
///   flutter test
void main() {
  late WaterViewModel vm;

  setUp(() {
    vm = WaterViewModel(WaterRepository(WaterDao(AppDatabase.instance)));
  });

  group('Su miktarı doğrulama', () {
    test('Boş giriş kabul edilmez', () {
      expect(vm.validateAmount(''), isNotNull);
      expect(vm.validateAmount('   '), isNotNull);
    });

    test('Sayı olmayan giriş kabul edilmez', () {
      expect(vm.validateAmount('abc'), isNotNull);
    });

    test('0 ve negatif kabul edilmez', () {
      expect(vm.validateAmount('0'), isNotNull);
      expect(vm.validateAmount('-100'), isNotNull);
    });

    test('2000 ml üstü kabul edilmez', () {
      expect(vm.validateAmount('2001'), isNotNull);
    });

    test('Geçerli miktarlar kabul edilir', () {
      expect(vm.validateAmount('1'), isNull);
      expect(vm.validateAmount('330'), isNull);
      expect(vm.validateAmount('2000'), isNull);
    });
  });

  group('Hedef doğrulama', () {
    test('Sınır dışı hedefler kabul edilmez', () {
      expect(vm.validateGoal(''), isNotNull);
      expect(vm.validateGoal('100'), isNotNull);
      expect(vm.validateGoal('20000'), isNotNull);
    });

    test('Geçerli hedef kabul edilir', () {
      expect(vm.validateGoal('1800'), isNull);
    });
  });

  group('Ana sayfa hesaplamaları', () {
    test('Kayıt yokken her şey sıfır', () {
      vm.todayTotal = 0;
      vm.dailyGoal = 2000;
      expect(vm.percent, 0);
      expect(vm.remaining, 2000);
      expect(vm.progress, 0);
    });

    test('Yarısı içildiğinde %50', () {
      vm.todayTotal = 1000;
      vm.dailyGoal = 2000;
      expect(vm.percent, 50);
      expect(vm.remaining, 1000);
      expect(vm.progress, 0.5);
    });

    test('Hedef aşılınca kalan 0, gösterge tam dolu', () {
      vm.todayTotal = 2400;
      vm.dailyGoal = 2000;
      expect(vm.percent, 120);
      expect(vm.remaining, 0);
      expect(vm.progress, 1.0);
    });
  });
}
