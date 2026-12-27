import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/shop_store.dart';

/// تظهر مكان الساعات أثناء التحميل، أو مع زر إعادة لو فشل فتح البيانات.
class ShopStatusView extends StatelessWidget {
  final ShopStore store;

  const ShopStatusView({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    if (store.status == ShopStatus.loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final failed = store.status == ShopStatus.failed;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              failed
                  ? 'The watches could not be loaded.'
                  : 'No watches to show yet.',
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 16, color: AppColors.ink),
            ),
            if (failed) ...[
              const SizedBox(height: 16),
              OutlinedButton(
                onPressed: store.load,
                child: const Text('Try again'),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
