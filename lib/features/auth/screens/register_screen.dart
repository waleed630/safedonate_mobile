import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../../core/models/user_model.dart';
import '../../../core/utils/validators.dart';
import '../../../shared/widgets/custom_button.dart';
import '../../../shared/widgets/custom_text_field.dart';
import '../providers/auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _confirm = TextEditingController();
  UserRole _role = UserRole.donor;
  bool _loading = false;

  @override
  void dispose() {
    _name.dispose();
    _email.dispose();
    _password.dispose();
    _confirm.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final ve = Validators.email(_email.text);
    final vp = Validators.password(_password.text, min: 8);
    final vc = Validators.confirmPassword(_password.text, _confirm.text);
    final vn = Validators.required(_name.text, 'Full name');
    if (ve != null || vp != null || vc != null || vn != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(ve ?? vp ?? vc ?? vn!)));
      return;
    }
    if (_role == UserRole.admin) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Admin cannot self-register.')));
      return;
    }
    setState(() => _loading = true);
    try {
      await context.read<AuthProvider>().register(
            username: _name.text.trim(),
            email: _email.text.trim(),
            password: _password.text,
            role: _role,
          );
      final auth = context.read<AuthProvider>();
      await auth.logout();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Account created. Please sign in.')));
        context.go('/login');
      }
    } catch (err) {
      if (mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('$err')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Register')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            CustomTextField(controller: _name, label: 'Full name'),
            const SizedBox(height: 12),
            CustomTextField(controller: _email, label: 'Email', keyboardType: TextInputType.emailAddress),
            const SizedBox(height: 12),
            CustomTextField(controller: _password, label: 'Password (min 8)', obscure: true),
            const SizedBox(height: 12),
            CustomTextField(controller: _confirm, label: 'Confirm password', obscure: true),
            const SizedBox(height: 16),
            const Text('I am registering as'),
            RadioListTile<UserRole>(
              title: const Text('Donor'),
              value: UserRole.donor,
              groupValue: _role,
              onChanged: (v) => setState(() => _role = v ?? UserRole.donor),
            ),
            RadioListTile<UserRole>(
              title: const Text('Fundraiser'),
              value: UserRole.fundraiser,
              groupValue: _role,
              onChanged: (v) => setState(() => _role = v ?? UserRole.fundraiser),
            ),
            const SizedBox(height: 12),
            CustomButton(label: 'Register', onPressed: _submit, loading: _loading),
            TextButton(onPressed: () => context.go('/login'), child: const Text('Back to login')),
          ],
        ),
      ),
    );
  }
}
