import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:zikirmatik_plus/models/dhikr.dart';
import 'package:zikirmatik_plus/services/storage_service.dart';

void main() {
  test('Dhikr model serialization and progress calculation', () {
    final dhikr = Dhikr(
      id: '1',
      name: 'Test Dhikr',
      target: 33,
      count: 10,
      colorValue: 0xFF6C63FF,
    );

    expect(dhikr.remaining, 23);
    expect(dhikr.isCompleted, false);
    expect(dhikr.progress, closeTo(10 / 33, 0.01));

    final json = dhikr.toJson();
    final restored = Dhikr.fromJson(json);

    expect(restored.id, '1');
    expect(restored.name, 'Test Dhikr');
    expect(restored.target, 33);
    expect(restored.count, 10);
  });

  test('StorageService test', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final storage = StorageService(prefs);

    final list = [
      Dhikr(
        id: '123',
        name: 'Elhamdülillah',
        target: 33,
        colorValue: 0xFF00BFA6,
      )
    ];

    await storage.saveDhikrList(list);
    final loaded = storage.loadDhikrList();

    expect(loaded.length, 1);
    expect(loaded.first.name, 'Elhamdülillah');
  });
}
