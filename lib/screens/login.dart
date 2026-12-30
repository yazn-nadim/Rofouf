import 'package:final_project/core/app_colors.dart';
import 'package:final_project/models/app_user.dart';
import 'package:final_project/screens/main_navigation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

class Login extends StatefulWidget {
  const Login({super.key});

  @override
  State<Login> createState() => _LoginState();
}

class _LoginState extends State<Login> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isNewAccount = false;

  String? _nameError;
  String? _phoneError;
  String? _passwordError;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _unfocus() => FocusScope.of(context).unfocus();

  void _resetForm(bool isNew) {
    _unfocus();
    setState(() {
      _isNewAccount = isNew;
      _nameController.clear();
      _phoneController.clear();
      _passwordController.clear();
      _nameError = null;
      _phoneError = null;
      _passwordError = null;
    });
  }

  InputDecoration _inputDecoration({
    required String hint,
    String? error,
    Widget? prefixIcon,
    Widget? suffixIcon,
  }) {
    final borderColor = error != null ? AppColors.danger : AppColors.border;
    final focusColor = error != null ? AppColors.danger : AppColors.navy;

    return InputDecoration(
      hintText: hint,
      prefixIcon: prefixIcon,
      suffixIcon: suffixIcon,
      filled: true,
      fillColor: AppColors.surfaceSoft,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: borderColor),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(14),
        borderSide: BorderSide(color: focusColor),
      ),
    );
  }

  Widget _buildErrorText(String? error) {
    if (error == null) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: Text(
        error,
        style: const TextStyle(color: AppColors.danger, fontSize: 12),
      ),
    );
  }

  void _submit() {
    _unfocus();
    final name = _nameController.text.trim();
    final phone = _phoneController.text.trim();
    final password = _passwordController.text.trim();

    setState(() {
      _nameError = _isNewAccount && name.isEmpty
          ? 'الحقل فارغ، يرجى كتابة الاسم'
          : null;
      _phoneError = phone.isEmpty
          ? 'الحقل فارغ، يرجى كتابة رقم الجوال'
          : (phone.length != 10
                ? 'رقم الجوال يجب أن يكون 10 أرقام'
                : null);
      _passwordError = password.isEmpty
          ? 'الحقل فارغ، يرجى كتابة كلمة المرور'
          : null;
    });

    if (_nameError != null || _phoneError != null || _passwordError != null) {
      return;
    }

    if (_isNewAccount) {
      final exists = appUsers.any((val) => val.phone == phone);
      if (exists) {
        setState(() => _phoneError = 'رقم الجوال مسجل مسبقاً');
        return;
      }
      final newUser = AppUser(
        id: '${appUsers.length + 1}',
        name: name,
        phone: phone,
        password: password,
      );
      appUsers.add(newUser);
      currentUser = newUser;
    } else {
      final matchedUser = appUsers
          .where((val) => val.phone == phone && val.password == password)
          .firstOrNull;
      if (matchedUser == null) {
        setState(() => _passwordError = 'بيانات الدخول غير صحيحة');
        return;
      }
      currentUser = matchedUser;
    }

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const MainNavigation()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _unfocus,
      behavior: HitTestBehavior.translucent,
      child: Scaffold(
        backgroundColor: AppColors.cream,
        body: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            child: Column(
              children: [
                Container(
                  width: 72,
                  height: 72,
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: AppColors.navy,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Image.asset(
                    'images/logo.jpg',
                    width: 72,
                    height: 72,
                    fit: BoxFit.cover,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'رفوف',
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'أهلاً بك، سجّل دخولك للمتابعة',
                  style: TextStyle(fontSize: 15, color: AppColors.textMuted),
                ),
                const SizedBox(height: 22),
                Container(
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(color: AppColors.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: ChoiceChip(
                              label: const SizedBox(
                                width: double.infinity,
                                child: Text(
                                  'تسجيل الدخول',
                                  textAlign: TextAlign.center,
                                  softWrap: false,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              selected: !_isNewAccount,
                              onSelected: (_) => _resetForm(false),
                              selectedColor: AppColors.navy,
                              backgroundColor: AppColors.surfaceSoft,
                              labelStyle: TextStyle(
                                color: !_isNewAccount
                                    ? Colors.white
                                    : AppColors.navy,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              showCheckmark: false,
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ChoiceChip(
                              label: const SizedBox(
                                width: double.infinity,
                                child: Text(
                                  'حساب جديد',
                                  textAlign: TextAlign.center,
                                  softWrap: false,
                                ),
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 10),
                              selected: _isNewAccount,
                              onSelected: (_) => _resetForm(true),
                              selectedColor: AppColors.navy,
                              backgroundColor: AppColors.surfaceSoft,
                              labelStyle: TextStyle(
                                color: _isNewAccount
                                    ? Colors.white
                                    : AppColors.navy,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                              showCheckmark: false,
                            ),
                          ),
                        ],
                      ),
                      if (_isNewAccount) ...[
                        const SizedBox(height: 20),
                        const Text(
                          'الاسم',
                          style: TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                            color: AppColors.navy,
                          ),
                        ),
                        const SizedBox(height: 8),
                        TextField(
                          controller: _nameController,
                          textInputAction: TextInputAction.next,
                          decoration: _inputDecoration(
                            hint: 'أدخل اسمك',
                            error: _nameError,
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              color: AppColors.textMuted,
                            ),
                          ),
                        ),
                        _buildErrorText(_nameError),
                      ],
                      const SizedBox(height: 20),
                      const Text(
                        'رقم الجوال',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                        ],
                        decoration: _inputDecoration(
                          hint: '09xxxxxxxx',
                          error: _phoneError,
                          prefixIcon: const Icon(
                            Icons.phone_rounded,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ),
                      _buildErrorText(_phoneError),
                      const SizedBox(height: 20),
                      const Text(
                        'كلمة المرور',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: AppColors.navy,
                        ),
                      ),
                      const SizedBox(height: 8),
                      TextField(
                        controller: _passwordController,
                        obscureText: _obscurePassword,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _submit(),
                        decoration: _inputDecoration(
                          hint: 'كلمة المرور',
                          error: _passwordError,
                          prefixIcon: const Icon(
                            Icons.lock_outline_rounded,
                            color: AppColors.textMuted,
                          ),
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_off_rounded
                                  : Icons.visibility_rounded,
                              color: AppColors.textMuted,
                            ),
                            onPressed: () => setState(
                              () => _obscurePassword = !_obscurePassword,
                            ),
                          ),
                        ),
                      ),
                      _buildErrorText(_passwordError),
                      const SizedBox(height: 32),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: _submit,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.navy,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: Text(
                            _isNewAccount ? 'إنشاء حساب' : 'تسجيل الدخول',
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}