import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'auth_model.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});
  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final form = GlobalKey<FormState>(),
      email = TextEditingController(),
      pass = TextEditingController();
  Future<void> submit() async {
    if (form.currentState?.validate() == true) {
      await context.read<AuthModel>().login(email.text.trim(), pass.text);
    }
  }

  @override
  void dispose() {
    email.dispose();
    pass.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final model = context.watch<AuthModel>();
    return Scaffold(
      appBar: AppBar(title: const Text('Atlas Trips')),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: Form(
            key: form,
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.all(24),
              children: [
                Text(
                  'Your travel notebook',
                  style: Theme.of(context).textTheme.headlineMedium,
                ),
                const Text(
                  'Use a sample email and a password of at least 8 characters for this classroom demo.',
                ),
                const SizedBox(height: 24),
                TextFormField(
                  controller: email,
                  keyboardType: TextInputType.emailAddress,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(labelText: 'Email'),
                  validator: (s) =>
                      RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                          .hasMatch(s?.trim() ?? '')
                      ? null
                      : 'Enter a valid email',
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: pass,
                  obscureText: true,
                  onFieldSubmitted: (_) => submit(),
                  decoration: const InputDecoration(labelText: 'Password'),
                  validator: (s) =>
                      (s ?? '').length >= 8 ? null : 'At least 8 characters',
                ),
                if (model.error case final error?)
                  Text(
                    error.message,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                const SizedBox(height: 20),
                FilledButton(
                  onPressed: model.busy ? null : submit,
                  child: model.busy
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
