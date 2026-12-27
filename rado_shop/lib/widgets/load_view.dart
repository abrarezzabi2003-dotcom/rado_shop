import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';

/// انتظار أو خطأ أو محتوى، نفس الشكل في كل الصفحات اللي تقرا من القاعدة.
class LoadView<T> extends StatelessWidget {
  final Future<T> future;
  final VoidCallback onRetry;
  final Widget Function(T data) builder;

  const LoadView({
    super.key,
    required this.future,
    required this.onRetry,
    required this.builder,
  });

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<T>(
      future: future,
      builder: (context, snapshot) {
        final data = snapshot.data;
        if (snapshot.hasError) {
          return Padding(
            padding: const EdgeInsets.only(top: 48),
            child: Column(
              children: [
                const Text(
                  'This could not be loaded.',
                  style: TextStyle(fontSize: 16, color: AppColors.ink),
                ),
                const SizedBox(height: 16),
                OutlinedButton(
                  onPressed: onRetry,
                  child: const Text('Try again'),
                ),
              ],
            ),
          );
        }
        if (data == null) {
          return const Padding(
            padding: EdgeInsets.only(top: 60),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        return builder(data);
      },
    );
  }
}
