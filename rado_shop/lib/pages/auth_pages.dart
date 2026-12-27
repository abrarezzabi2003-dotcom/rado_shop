import 'package:material_ui/material_ui.dart';

import '../core/app_theme.dart';
import '../core/fade_page_route.dart';
import '../data/account.dart';
import '../data/shop_store.dart';
import '../widgets/classic_dial.dart';
import '../widgets/line_field.dart';
import '../widgets/luxury_button.dart';
import '../widgets/page_frame.dart';
import '../widgets/section_title.dart';
import '../widgets/shop_app_bar.dart';
import 'app_navigation.dart';

/// الصفحة اللي تتفتح بعد الدخول أو التسجيل.
enum AfterAuth { account, checkout }

void _finish(BuildContext context, AfterAuth next) {
  if (ShopScope.read(context).account?.isAdmin ?? false) {
    AppNavigation.openTab(context, 4);
    return;
  }
  switch (next) {
    case AfterAuth.account:
      AppNavigation.openTab(context, 4);
    case AfterAuth.checkout:
      AppNavigation.replaceWithCheckout(context);
  }
}

void _switchTo(BuildContext context, Widget page) {
  Navigator.pushReplacement(
    context,
    FadePageRoute<void>(
      animate: !MediaQuery.disableAnimationsOf(context),
      builder: (context) => page,
    ),
  );
}

class SignInPage extends StatefulWidget {
  final AfterAuth next;

  const SignInPage({super.key, required this.next});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ShopScope.read(context).signIn(
      email: _email.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (result == AuthResult.ok) {
      _finish(context, widget.next);
      return;
    }
    setState(() {
      _busy = false;
      // ما نقولوش أي وحدة منهم الغلط
      _error = result == AuthResult.wrongDetails
          ? 'The email or password is not right.'
          : 'Could not sign in. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      form: _form,
      title: 'Welcome',
      note: widget.next == AfterAuth.checkout
          ? 'Sign in to place your order\nand follow it from your account.'
          : 'Sign in to follow your orders.',
      error: _error,
      button: _busy ? 'Signing in' : 'Sign in',
      onSubmit: _busy ? null : _submit,
      question: 'New here?',
      answer: 'Create an account',
      onAnswer: () => _switchTo(context, RegisterPage(next: widget.next)),
      // للشكل فقط في النسخة التجريبية
      onForgot: () {},
      fields: [
        LineField(
          label: 'Email',
          controller: _email,
          autofill: AutofillHints.email,
          keyboard: TextInputType.emailAddress,
          validator: FieldCheck.email,
        ),
        LineField(
          label: 'Password',
          controller: _password,
          autofill: AutofillHints.password,
          secret: true,
          last: true,
          validator: FieldCheck.filled('Enter your password'),
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}

class RegisterPage extends StatefulWidget {
  final AfterAuth next;

  const RegisterPage({super.key, required this.next});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final _form = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _phone = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _phone.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    final result = await ShopScope.read(context).register(
      fullName: _name.text,
      email: _email.text,
      phone: _phone.text,
      password: _password.text,
    );
    if (!mounted) return;
    if (result == AuthResult.ok) {
      _finish(context, widget.next);
      return;
    }
    setState(() {
      _busy = false;
      _error = result == AuthResult.emailTaken
          ? 'This email already has an account. Sign in instead.'
          : 'Could not create the account. Try again.';
    });
  }

  @override
  Widget build(BuildContext context) {
    return _AuthFrame(
      form: _form,
      title: 'Create your account',
      error: _error,
      button: _busy ? 'Creating account' : 'Create account',
      onSubmit: _busy ? null : _submit,
      question: 'Have an account?',
      answer: 'Sign in',
      onAnswer: () => _switchTo(context, SignInPage(next: widget.next)),
      fields: [
        LineField(
          label: 'Full name',
          controller: _name,
          autofill: AutofillHints.name,
          capitalize: TextCapitalization.words,
          validator: FieldCheck.filled('Enter your name'),
        ),
        LineField(
          label: 'Email',
          controller: _email,
          autofill: AutofillHints.email,
          keyboard: TextInputType.emailAddress,
          validator: FieldCheck.email,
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
          label: 'Password',
          controller: _password,
          autofill: AutofillHints.newPassword,
          secret: true,
          last: true,
          validator: FieldCheck.newPassword,
          onSubmitted: (_) => _submit(),
        ),
      ],
    );
  }
}

/// الشكل المشترك بين الدخول والتسجيل.
class _AuthFrame extends StatelessWidget {
  final GlobalKey<FormState> form;
  final String title;
  final String? note;
  final List<Widget> fields;
  final String? error;
  final String button;
  final VoidCallback? onSubmit;
  final String question;
  final String answer;
  final VoidCallback onAnswer;
  final VoidCallback? onForgot;

  const _AuthFrame({
    required this.form,
    required this.title,
    required this.fields,
    required this.button,
    required this.onSubmit,
    required this.question,
    required this.answer,
    required this.onAnswer,
    this.note,
    this.error,
    this.onForgot,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const ShopAppBar(),
      body: SingleChildScrollView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          children: [
            const DialHeader(),
            PageBody(
              padding: const EdgeInsets.only(top: 24, bottom: 32),
              child: Form(
                key: form,
                child: AutofillGroup(
                  child: Column(
                    children: [
                      SectionTitle([title], fontSize: 43),
                      if (note != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          note!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 15,
                            height: 1.5,
                            color: AppColors.ink.withValues(alpha: 0.7),
                          ),
                        ),
                      ],
                      const SizedBox(height: 4),
                      ...fields,
                      if (onForgot != null)
                        Align(
                          alignment: Alignment.centerRight,
                          child: _TextLink('Forgot password?', onForgot!),
                        ),
                      if (error != null)
                        Padding(
                          padding: const EdgeInsets.only(top: 14),
                          child: Semantics(
                            liveRegion: true,
                            child: Text(
                              error!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 14.5,
                                color: AppColors.error,
                              ),
                            ),
                          ),
                        ),
                      SizedBox(height: onForgot == null ? 26 : 12),
                      SizedBox(
                        width: double.infinity,
                        child: LuxuryButton(
                          label: button,
                          onPressed: onSubmit,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        spacing: 5,
                        children: [
                          Text(
                            question,
                            style: TextStyle(
                              fontSize: 15,
                              color: AppColors.ink.withValues(alpha: 0.7),
                            ),
                          ),
                          _TextLink(answer, onAnswer),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _TextLink extends StatelessWidget {
  final String text;
  final VoidCallback onTap;

  const _TextLink(this.text, this.onTap);

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Padding(
        // مساحة ضغط مريحة حول الكلمة
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Container(
          padding: const EdgeInsets.only(bottom: 1),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: AppColors.gold)),
          ),
          child: Text(
            text,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              fontSize: 14.5,
              color: AppColors.deepGold,
            ),
          ),
        ),
      ),
    );
  }
}
