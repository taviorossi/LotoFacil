import 'package:flutter_test/flutter_test.dart';
import 'package:lotofacil/providers/spending_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('a limit set while the stored one loads is not overwritten', () async {
    SharedPreferences.setMockInitialValues({'spending_monthly_limit': 200.0});
    final provider = SpendingProvider();
    await provider.setMonthlyLimit(50);
    await Future<void>.delayed(Duration.zero);
    expect(provider.monthlyLimit, 50);
  });

  test('the stored limit is restored; zero removes it', () async {
    SharedPreferences.setMockInitialValues({'spending_monthly_limit': 200.0});
    final provider = SpendingProvider();
    await Future<void>.delayed(Duration.zero);
    expect(provider.monthlyLimit, 200);
    await provider.setMonthlyLimit(0);
    expect(provider.monthlyLimit, isNull);
    expect((await SharedPreferences.getInstance()).getDouble('spending_monthly_limit'), isNull);
  });
}
