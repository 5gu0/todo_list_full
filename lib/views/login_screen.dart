import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/auth_controller.dart';
import '../config/auth_config.dart';
import '../utils/theme.dart';
import 'home_screen.dart';
import '../widgets/gradient_background.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  _LoginScreenState createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  late final AuthController _authController;
  String? _loginNotice;
  
  @override
  void initState() {
    super.initState();
    try {
      _authController = Get.find<AuthController>();
    } catch (e) {
      _authController = Get.put(AuthController());
    }
    _loadNotice();
  }
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final _formKey = GlobalKey<FormState>();
  bool _obscurePassword = true;

  Future<void> _loadNotice() async {
    final n = await AuthConfig.loadLoginNotice();
    if (!mounted) return;
    setState(() {
      _loginNotice = n;
    });
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _handleLogin() async {
    if (_formKey.currentState!.validate()) {
      bool success = await _authController.login(
        _usernameController.text.trim(),
        _passwordController.text,
      );
      if (success && mounted) {
        Get.offAll(() => const HomeScreen());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: GradientBackground(
        child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20.0),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Icon
                  Icon(
                    Icons.task_alt,
                    size: 80,
                    color: primaryClr,
                  ),
                  SizedBox(height: 20),
                  // Welcome Text
                  Text(
                    "مرحباً بك",
                    style: headingStyle.copyWith(fontSize: 32),
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 10),
                  Text(
                    "قم بتسجيل الدخول للمتابعة",
                    style: subTitleStyle,
                    textAlign: TextAlign.center,
                  ),
                  SizedBox(height: 50),
                  // Username Field
                  TextFormField(
                    controller: _usernameController,
                    decoration: InputDecoration(
                      labelText: "اسم المستخدم",
                      hintText: "أدخل اسم المستخدم",
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال اسم المستخدم';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 20),
                  // Password Field
                  TextFormField(
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    decoration: InputDecoration(
                      labelText: "كلمة المرور",
                      hintText: "أدخل كلمة المرور",
                      prefixIcon: Icon(Icons.lock_outline),
                      suffixIcon: IconButton(
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_outlined
                              : Icons.visibility_off_outlined,
                        ),
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'يرجى إدخال كلمة المرور';
                      }
                      return null;
                    },
                  ),
                  SizedBox(height: 30),
                  // Autofill Button
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton.icon(
                      onPressed: () async {
                        final users = await AuthConfig.loadLocalUsers();
                        if (!mounted) return;
                        if (users.isEmpty) {
                          Get.snackbar(
                            'لا يوجد مستخدمون',
                            'حدّث الملف assets/credentials.json ثم أعد المحاولة',
                            snackPosition: SnackPosition.BOTTOM,
                          );
                          return;
                        }
                        showModalBottomSheet(
                          context: context,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
                          ),
                          builder: (_) {
                            return ListView.separated(
                              padding: EdgeInsets.all(16),
                              itemCount: users.length,
                              separatorBuilder: (_, __) => SizedBox(height: 8),
                              itemBuilder: (_, i) {
                                final u = users[i];
                                return ListTile(
                                  leading: Icon(Icons.person_outline),
                                  title: Text(u['username'] ?? ''),
                                  subtitle: Text((u['email'] ?? '').toString()),
                                  trailing: TextButton(
                                    child: Text('تعبئة'),
                                    onPressed: () {
                                      _usernameController.text = (u['username'] ?? '').toString();
                                      _passwordController.text = (u['password'] ?? '').toString();
                                      Navigator.of(context).pop();
                                    },
                                  ),
                                );
                              },
                            );
                          },
                        );
                      },
                      icon: Icon(Icons.auto_fix_high, color: primaryClr),
                      label: Text('تعبئة تلقائية'),
                    ),
                  ),
                  // Login Button
                  Obx(() => ElevatedButton(
                    onPressed: _authController.isLoading.value
                        ? null
                        : _handleLogin,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryClr,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(vertical: 15),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    child: _authController.isLoading.value
                        ? SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                Colors.white,
                              ),
                            ),
                          )
                        : Text(
                            "تسجيل الدخول",
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                  )),
                  SizedBox(height: 20),
                  // Info Text
                  Container(
                    padding: EdgeInsets.all(15),
                    decoration: BoxDecoration(
                      color: primaryClr.withOpacity(0.08),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: primaryClr.withOpacity(0.25),
                      ),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "معلومات للاختبار:",
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            color: Theme.of(context).colorScheme.onSurface,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          _loginNotice ?? "يتم التحقق محلياً من credentials.json. استخدم زر \"تعبئة تلقائية\" لاختيار المستخدم.",
                          style: subTitleStyle.copyWith(fontSize: 12),
                          textAlign: TextAlign.center,
                        ),
                      ],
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