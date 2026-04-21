import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/constants/app_config.dart';
import '../../../core/models/user_model.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  UserRole? _role;
  bool _loading = false;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final e = Validators.email(_email.text);
    final p = Validators.password(_password.text, min: 6);
    if (e != null || p != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(e ?? p!)));
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().login(_email.text, _password.text, role: _role);
      if (mounted) context.go('/campaigns');
    } catch (err) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$err')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Login')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(controller: _email, label: 'Email', keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            CustomTextField(controller: _password, label: 'Password', obscure: true),
            const SizedBox(height: 8),
            Text(
              'Demo accounts (password for all: ${AppConfig.demoPassword}): john@example.com · fundraiser@example.com · admin@example.com',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: Text('Role (optional)', style: Theme.of(context).textTheme.titleSmall),
            ),
            Wrap(
              spacing: 8,
              children: UserRole.values.map((r) {
                return ChoiceChip(
                  label: Text(userRoleLabel(r)),
                  selected: _role == r,
                  onSelected: (_) => setState(() => _role = _role == r ? null : r),
                );
              }).toList(),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Password reset is not wired for mobile yet.')),
              ),
              child: const Text('Forgot Password?'),
            ),
            const SizedBox(height: 12),
            CustomButton(label: 'Login', onPressed: _submit, loading: _loading),
            TextButton(onPressed: () => context.go('/register'), child: const Text('Create an account')),
          ],
        ),
      ),
    );
  }
}
