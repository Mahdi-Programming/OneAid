import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:oneaid/models/models.dart';
import 'package:oneaid/state/auth_state.dart';
import 'package:oneaid/widgets/common_widgets.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  group('phone validation', () {
    test('accepts valid Bangladeshi numbers', () {
      expect(validatePhone('01712345678'), isNull);
      expect(validatePhone('+8801712345678'), isNull);
      expect(validatePhone('017 1234-5678'), isNull);
    });
    test('rejects invalid or empty numbers', () {
      expect(validatePhone(''), isNotNull);
      expect(validatePhone('12345'), isNotNull);
      expect(validatePhone('02712345678'), isNotNull);
    });
  });

  test('maskPhone hides the middle digits', () {
    expect(maskPhone('01712345678'), '017*****678');
  });

  group('accounts', () {
    test('register then log in', () async {
      final auth = AuthState();
      expect(
          await auth.register(
              email: 'a@x.com', phone: '01712345678', password: 'secret1'),
          isNull);
      auth.logout();
      expect(await auth.login('a@x.com', 'secret1'), LoginResult.ok);
      auth.logout();
      expect(await auth.login('01712345678', 'secret1'), LoginResult.ok);
    });
    test('wrong password and unknown account', () async {
      final auth = AuthState();
      await auth.register(
          email: 'a@x.com', phone: '01712345678', password: 'secret1');
      auth.logout();
      expect(await auth.login('a@x.com', 'nope123'), LoginResult.wrongPassword);
      expect(await auth.login('b@x.com', 'secret1'), LoginResult.notFound);
    });
    test('duplicate email or phone is rejected', () async {
      final auth = AuthState();
      await auth.register(
          email: 'a@x.com', phone: '01712345678', password: 'secret1');
      expect(
          await auth.register(
              email: 'A@x.com', phone: '01899999999', password: 'secret1'),
          'dup');
      expect(
          await auth.register(
              email: 'c@x.com', phone: '01712345678', password: 'secret1'),
          'dup');
    });
  });
}
