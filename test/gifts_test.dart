import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:dry_fix_qr/core/network/api_client.dart';
import 'package:dry_fix_qr/core/network/api_result.dart';
import 'package:dry_fix_qr/models/qr_verify_response.dart' show GiftItem;
import 'package:dry_fix_qr/services/gift_service.dart';
import 'package:dry_fix_qr/viewmodels/gift_view_model.dart';
import 'package:dry_fix_qr/views/gifts/gifts_view.dart';
import '../tool/gift_fixtures.dart';

class _Fake extends GiftService {
  _Fake() : super(ApiClient());
  @override
  Future<ApiResult<List<GiftItem>>> fetchGifts() async => Success(GiftService.parseGifts(giftsJson));
}

void main() {
  test('hediye listesi parse edilir', () {
    final g = GiftService.parseGifts(giftsJson);
    expect(g.length, 5);
    expect(g.first.stockWaiting, isTrue);
    expect(g[3].deliveredAt, isNotNull);
  });

  testWidgets('sayfa çizilir, filtreler çalışır', (tester) async {
    tester.view.physicalSize = const Size(1206, 2622);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      home: ChangeNotifierProvider(create: (_) => GiftViewModel(_Fake()), child: const GiftsView()),
    ));
    await tester.pumpAndSettle();
    expect(find.text('4 hediye'), findsOneWidget); // iptal sayılmaz
    expect(find.textContaining('stokta yok'), findsOneWidget);

    await tester.tap(find.text('Teslim edilen'));
    await tester.pumpAndSettle();
    expect(find.text('DryFix Şapka'), findsOneWidget);
    expect(find.text('Hediye Çizme'), findsNothing);
  });
}
