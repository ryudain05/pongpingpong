import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pingpong_app/app/app.dart';

void main() {
  testWidgets('App starts and renders login screen', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: App()));
    await tester.pump();

    // 로그인 화면이 브랜드명과 카카오 시작 버튼을 렌더링해야 한다.
    expect(find.text('퐁핑퐁'), findsOneWidget);
    expect(find.text('카카오로 시작하기'), findsOneWidget);
  });
}
