import 'package:flutter/material.dart';

class LoginScreen extends StatefulWidget {
  final String initialName;
  final String? initialEmail;
  final void Function({required String name, String? email, required bool isGuest})
      onLoginSuccess;

  const LoginScreen({
    super.key,
    required this.initialName,
    this.initialEmail,
    required this.onLoginSuccess,
  });

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _nameController;
  late final TextEditingController _emailController;
  bool _showEmailForm = false;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(
      text: widget.initialName == 'ضيف' || widget.initialName == 'لاعب'
          ? ''
          : widget.initialName,
    );
    _emailController = TextEditingController(text: widget.initialEmail ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _loginAsGuest() {
    final customName = _nameController.text.trim();
    widget.onLoginSuccess(
      name: customName.isEmpty ? 'ضيف' : customName,
      email: null,
      isGuest: true,
    );
  }

  void _loginWithEmail() {
    if (!_showEmailForm) {
      setState(() => _showEmailForm = true);
      return;
    }
    if (!(_formKey.currentState?.validate() ?? false)) return;

    final email = _emailController.text.trim();
    final rawName = _nameController.text.trim();
    final derivedName = rawName.isNotEmpty
        ? rawName
        : email.split('@').first.replaceAll('.', ' ');

    widget.onLoginSuccess(
      name: derivedName.isEmpty ? 'لاعب' : derivedName,
      email: email,
      isGuest: false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Scaffold(
        body: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Color(0xFF145339),
                Color(0xFF1E6B4B),
                Color(0xFFFBF5E8),
              ],
              stops: [0.0, 0.34, 0.34],
            ),
          ),
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.14),
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: const Color(0xFFE7A922),
                          width: 2,
                        ),
                      ),
                      child: const Icon(
                        Icons.workspace_premium_rounded,
                        size: 56,
                        color: Color(0xFFFFD166),
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'تحدي الشام والثقافة',
                      style: TextStyle(
                        fontSize: 25,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'مسلسلات • دينية • رياضة • تاريخ سورية',
                      style: TextStyle(
                        fontSize: 13,
                        color: Color(0xFFE5F5EC),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            const Text(
                              'أهلاً بك! اختر طريقة الدخول',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF1A2E25),
                              ),
                            ),
                            const SizedBox(height: 16),
                            TextFormField(
                              controller: _nameController,
                              decoration: InputDecoration(
                                labelText: 'الاسم المستعار (اختياري)',
                                prefixIcon: const Icon(
                                  Icons.person_rounded,
                                  color: Color(0xFF1E6B4B),
                                ),
                                filled: true,
                                fillColor: const Color(0xFFF8FAF9),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(14),
                                  borderSide: BorderSide(
                                    color: Colors.grey.shade300,
                                  ),
                                ),
                              ),
                            ),
                            if (_showEmailForm) ...[
                              const SizedBox(height: 12),
                              TextFormField(
                                controller: _emailController,
                                keyboardType: TextInputType.emailAddress,
                                textDirection: TextDirection.ltr,
                                textAlign: TextAlign.right,
                                decoration: InputDecoration(
                                  labelText: 'البريد الإلكتروني',
                                  hintText: 'name@example.com',
                                  prefixIcon: const Icon(
                                    Icons.email_rounded,
                                    color: Color(0xFF1E6B4B),
                                  ),
                                  filled: true,
                                  fillColor: const Color(0xFFF8FAF9),
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(14),
                                  ),
                                ),
                                validator: (value) {
                                  final v = (value ?? '').trim();
                                  if (v.isEmpty) {
                                    return 'يرجى إدخال البريد الإلكتروني';
                                  }
                                  if (!v.contains('@') || !v.contains('.')) {
                                    return 'صيغة البريد الإلكتروني غير صحيحة';
                                  }
                                  return null;
                                },
                              ),
                            ],
                            const SizedBox(height: 18),
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF1E6B4B),
                                foregroundColor: Colors.white,
                                padding: const EdgeInsets.symmetric(vertical: 14),
                                elevation: 2,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _loginWithEmail,
                              icon: const Icon(Icons.mail_outline_rounded),
                              label: Text(
                                _showEmailForm
                                    ? 'تأكيد الدخول بالبريد'
                                    : 'تسجيل الدخول بالبريد الإلكتروني',
                                style: const TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 10),
                            OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                foregroundColor: const Color(0xFF1E6B4B),
                                side: const BorderSide(
                                  color: Color(0xFF1E6B4B),
                                  width: 1.5,
                                ),
                                padding: const EdgeInsets.symmetric(vertical: 13),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                              ),
                              onPressed: _loginAsGuest,
                              icon: const Icon(Icons.bolt_rounded),
                              label: const Text(
                                'الدخول كضيف سريع',
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
