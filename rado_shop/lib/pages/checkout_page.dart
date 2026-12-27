import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../data/order.dart';
import '../data/shop_store.dart';
import '../data/watch.dart';
import '../widgets/line_field.dart';
import '../widgets/luxury_button.dart';
import '../widgets/page_frame.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_app_bar.dart';
import '../widgets/watch_strip.dart';
import 'app_navigation.dart';

/// إتمام الطلب: بيانات التوصيل ومراجعة الساعات.
class CheckoutPage extends StatefulWidget {
  const CheckoutPage({super.key});

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _city = TextEditingController();
  final _address = TextEditingController();

  bool _placing = false;
  bool _filled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_filled) return;
    _filled = true;
    final account = ShopScope.read(context).account;
    if (account == null) return;
    _name.text = account.fullName;
    _phone.text = account.phone;
    _city.text = account.city;
    _address.text = account.address;
  }

  @override
  void dispose() {
    _name.dispose();
    _phone.dispose();
    _city.dispose();
    _address.dispose();
    super.dispose();
  }

  Future<void> _place() async {
    if (_placing) return;
    if (!_form.currentState!.validate()) return;

    FocusScope.of(context).unfocus();
    setState(() => _placing = true);
    final messenger = ScaffoldMessenger.of(context);

    final placed = await ShopScope.read(context).placeOrder(
      DeliveryDetails(
        fullName: _name.text.trim(),
        phone: _phone.text.trim(),
        city: _city.text.trim(),
        address: _address.text.trim(),
      ),
    );
    if (!mounted) return;

    if (!placed) {
      setState(() => _placing = false);
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Could not place the order. Try again.'),
        ),
      );
      return;
    }
    // الطلب الجديد يظهر أول واحد في الحساب
    AppNavigation.openTab(context, 4);
    messenger.showSnackBar(const SnackBar(content: Text('Order placed')));
  }

  @override
  Widget build(BuildContext context) {
    final store = ShopScope.of(context);
    final lines = store.cart;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: ShopAppBar(onCart: () => Navigator.maybePop(context)),
      bottomNavigationBar: ActionBar(
        child: LuxuryButton(
          label: _placing ? 'Placing order' : 'Place order',
          trailing: lines.isEmpty ? null : formatPrice(store.totalCents),
          onPressed: _placing || lines.isEmpty ? null : _place,
        ),
      ),
      body: Form(
        key: _form,
        child: SingleChildScrollView(
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          child: PageBody(
            padding: const EdgeInsets.only(top: 40, bottom: 56),
            child: Column(
              children: [
                const SectionTitle(['Checkout']),
                const SizedBox(height: 12),
                Text(
                  'Tell us where to deliver your watches',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 15,
                    color: AppColors.ink.withValues(alpha: 0.7),
                  ),
                ),
                const SizedBox(height: 14),
                AutofillGroup(child: _deliveryFields()),
                if (lines.isNotEmpty) ...[
                  const SizedBox(height: 44),
                  const PartTitle('Your watches'),
                  const SizedBox(height: 16),
                  WatchStrip(
                    images: [for (final line in lines) line.watch.image],
                    count: store.cartCount,
                    totalCents: store.totalCents,
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _deliveryFields() {
    return Column(
      children: [
        LineField(
          label: 'Full name',
          controller: _name,
          autofill: AutofillHints.name,
          capitalize: TextCapitalization.words,
          validator: FieldCheck.filled('Enter your name'),
        ),
        LineField(
          label: 'Phone',
          controller: _phone,
          autofill: AutofillHints.telephoneNumber,
          keyboard: TextInputType.phone,
          formatters: FieldCheck.phoneInput,
          validator: FieldCheck.phone,
        ),
        LineField(
          label: 'City',
          controller: _city,
          autofill: AutofillHints.addressCity,
          capitalize: TextCapitalization.words,
          validator: FieldCheck.filled('Enter your city'),
        ),
        LineField(
          label: 'Address',
          controller: _address,
          autofill: AutofillHints.fullStreetAddress,
          capitalize: TextCapitalization.sentences,
          last: true,
          validator: FieldCheck.filled('Enter your address'),
        ),
      ],
    );
  }
}
