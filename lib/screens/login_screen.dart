import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../main.dart';
import '../services/member_api.dart';
import '../state/member_state.dart';

/// 登入 / 註冊. Pops with `true` once logged in.
class LoginScreen extends StatefulWidget {
  final bool startWithRegister;
  const LoginScreen({super.key, this.startWithRegister = false});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _phone = TextEditingController();
  final _name = TextEditingController();
  final _password = TextEditingController();
  late bool _isRegister = widget.startWithRegister;
  bool _busy = false;
  bool _showPassword = false;
  String? _error;

  @override
  void dispose() {
    _phone.dispose();
    _name.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final members = context.read<MemberState>();
    try {
      if (_isRegister) {
        await members.register(_phone.text.trim(), _name.text.trim(), _password.text);
      } else {
        await members.login(_phone.text.trim(), _password.text);
      }
      if (mounted) Navigator.pop(context, true);
    } on ApiException catch (e) {
      setState(() => _error = e.message);
    } catch (e) {
      setState(() => _error = '發生錯誤，請稍後再試');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_isRegister ? '註冊會員' : '會員登入',
            style: const TextStyle(fontWeight: FontWeight.bold)),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.account_circle, size: 80, color: AppColors.primary),
              const SizedBox(height: 8),
              Text(
                _isRegister ? '加入會員，消費累積點數、領取優惠券' : '歡迎回來！',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.grey.shade600, fontSize: 15),
              ),
              const SizedBox(height: 24),
              TextFormField(
                controller: _phone,
                keyboardType: TextInputType.phone,
                autofillHints: const [AutofillHints.telephoneNumber],
                maxLength: 10,
                decoration: const InputDecoration(
                  labelText: '手機號碼',
                  hintText: '0912345678',
                  prefixIcon: Icon(Icons.phone_iphone),
                  border: OutlineInputBorder(),
                  counterText: '',
                ),
                validator: (v) => RegExp(r'^09\d{8}$').hasMatch(v?.trim() ?? '')
                    ? null
                    : '請輸入 09 開頭的 10 碼手機號碼',
              ),
              const SizedBox(height: 16),
              if (_isRegister) ...[
                TextFormField(
                  controller: _name,
                  maxLength: 20,
                  decoration: const InputDecoration(
                    labelText: '暱稱',
                    prefixIcon: Icon(Icons.badge_outlined),
                    border: OutlineInputBorder(),
                    counterText: '',
                  ),
                  validator: (v) => (v?.trim().isEmpty ?? true) ? '請輸入暱稱' : null,
                ),
                const SizedBox(height: 16),
              ],
              TextFormField(
                controller: _password,
                obscureText: !_showPassword,
                autofillHints: [_isRegister ? AutofillHints.newPassword : AutofillHints.password],
                decoration: InputDecoration(
                  labelText: '密碼',
                  helperText: _isRegister ? '至少 6 個字元' : null,
                  prefixIcon: const Icon(Icons.lock_outline),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(_showPassword ? Icons.visibility_off : Icons.visibility),
                    onPressed: () => setState(() => _showPassword = !_showPassword),
                  ),
                ),
                onFieldSubmitted: (_) => _submit(),
                validator: (v) => (v ?? '').length < 6 ? '密碼至少 6 個字元' : null,
              ),
              if (_error != null) ...[
                const SizedBox(height: 16),
                Text(_error!, textAlign: TextAlign.center, style: const TextStyle(color: Colors.red)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: const StadiumBorder(),
                ),
                onPressed: _busy ? null : _submit,
                child: _busy
                    ? const SizedBox(
                        width: 22, height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.5, color: Colors.white))
                    : Text(_isRegister ? '註冊' : '登入',
                        style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                          _isRegister = !_isRegister;
                          _error = null;
                        }),
                child: Text(_isRegister ? '已經有帳號了？登入' : '還沒有帳號？註冊會員'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
