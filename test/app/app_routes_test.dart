import 'package:flutter_test/flutter_test.dart';
import 'package:hidden_world/app/router/app_routes.dart';

void main() {
  test('a level has one plain URL', () {
    expect(AppRoutes.level('l'), '/home/play/l');
  });
}
