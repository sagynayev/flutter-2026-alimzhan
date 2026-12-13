import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'profile_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _form = GlobalKey<FormState>();
  String? _error;

  Future<void> _submit() async {
    if (_form.currentState?.validate() != true) return;
    setState(() => _error = null);
    try {
      await context.read<ProfileModel>().signIn();
    } on Exception {
      if (mounted) setState(() => _error = 'Could not save your session.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final busy = context.select<ProfileModel, bool>((model) => model.busy);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Form(
                    key: _form,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      mainAxisSize: MainAxisSize.min,
                      children: _fields(busy),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  List<Widget> _fields(bool busy) => [
    const Icon(Icons.restaurant_menu, size: 48),
    const SizedBox(height: 12),
    Text('Meal Week', style: Theme.of(context).textTheme.headlineMedium),
    const Text('Find recipes for what you have and plan the week.'),
    const SizedBox(height: 20),
    TextFormField(
      enabled: !busy,
      keyboardType: TextInputType.emailAddress,
      textInputAction: TextInputAction.next,
      decoration: const InputDecoration(labelText: 'Email'),
      validator: (value) =>
          RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(value?.trim() ?? '')
          ? null
          : 'Enter a valid email.',
    ),
    const SizedBox(height: 12),
    TextFormField(
      enabled: !busy,
      obscureText: true,
      decoration: const InputDecoration(labelText: 'Demo password'),
      onFieldSubmitted: busy ? null : (_) => _submit(),
      validator: (value) =>
          (value?.length ?? 0) >= 8 ? null : 'Use at least 8 characters.',
    ),
    const SizedBox(height: 12),
    if (_error case final error?)
      Text(error, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    FilledButton(
      onPressed: busy ? null : _submit,
      child: busy
          ? const SizedBox.square(
              dimension: 20,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Sign in'),
    ),
    const Text('Demo account: use a made-up password.'),
  ];
}
