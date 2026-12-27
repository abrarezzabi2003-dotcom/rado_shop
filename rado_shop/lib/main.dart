import 'package:material_ui/material_ui.dart';

import 'core/app_theme.dart';
import 'core/brand.dart';
import 'data/shop_store.dart';
import 'pages/home_page.dart';
import 'pages/splash_page.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(WatchStoreApp(store: ShopStore()));
}

class WatchStoreApp extends StatelessWidget {
  final ShopStore store;

  const WatchStoreApp({super.key, required this.store});

  @override
  Widget build(BuildContext context) {
    return ShopScope(
      store: store,
      child: MaterialApp(
        title: Brand.name,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        home: SplashPage(
          prepare: store.load,
          homeBuilder: (context) => const HomePage(),
        ),
      ),
    );
  }
}
