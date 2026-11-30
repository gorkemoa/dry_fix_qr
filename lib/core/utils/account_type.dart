import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';
import '../../viewmodels/home_view_model.dart';

/// Giriş yapan hesap satıcı mı? Satıcılar barkod okutarak DryPara
/// kazanamaz, bu yüzden QR okutma girişleri onlara gösterilmez.
///
/// `HomeViewModel` sağlanmamışsa (ör. önizleme ve testler) usta sayılır.
/// `build` dışında (dokunma işleyicilerinde) `listen: false` ver.
bool isSellerAccount(BuildContext context, {bool listen = true}) {
  try {
    return Provider.of<HomeViewModel>(context, listen: listen).user?.isSeller ??
        false;
  } on ProviderNotFoundException {
    return false;
  }
}
