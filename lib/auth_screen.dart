import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthScreen extends StatefulWidget {
  @override
  _AuthScreenState createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  final nameController = TextEditingController();
  final ageController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  bool obscurePassword = true;
  bool obscureConfirm = true;

  // 📧 проверка email
  bool isValidEmail(String email) {
    final regex = RegExp(r'^[\w\.-]+@([\w-]+\.)+[\w-]{2,4}$');
    return regex.hasMatch(email);
  }

  bool isValid() {
    if (!isValidEmail(emailController.text)) return false;

    if (isLogin) {
      return emailController.text.isNotEmpty &&
          passwordController.text.isNotEmpty;
    } else {
      return nameController.text.isNotEmpty &&
          ageController.text.isNotEmpty &&
          emailController.text.isNotEmpty &&
          passwordController.text.isNotEmpty &&
          confirmPasswordController.text.isNotEmpty &&
          passwordController.text == confirmPasswordController.text;
    }
  }

  Future<void> saveUser() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setString('email', emailController.text);
    await prefs.setString('password', passwordController.text);
    await prefs.setString('name', nameController.text);
    await prefs.setString('age', ageController.text);
  }

  Future<bool> loginUser() async {
    final prefs = await SharedPreferences.getInstance();

    return prefs.getString('email') == emailController.text &&
        prefs.getString('password') == passwordController.text;
  }

  void handleSubmit() async {
    if (!isValid()) return;

    if (isLogin) {
      bool success = await loginUser();

      if (success) {
        Navigator.pushReplacementNamed(context, '/home');
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Неверные данные')),
        );
      }
    } else {
      await saveUser();
      Navigator.pushReplacementNamed(context, '/home');
    }
  }

  Widget buildTextField(
    String hint,
    IconData icon,
    TextEditingController controller, {
    bool obscure = false,
    VoidCallback? toggle,
  }) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        obscureText: obscure,
        onChanged: (_) => setState(() {}), // 🔥 обновление UI
        decoration: InputDecoration(
          prefixIcon: Icon(icon),
          hintText: hint,

          // 📧 подсказка email
          helperText: hint == "Email"
              ? "Пример: example@gmail.com"
              : null,

          // ❌ ошибка email
          errorText: hint == "Email" &&
                  emailController.text.isNotEmpty &&
                  !isValidEmail(emailController.text)
              ? "Неверный формат email"
              : null,

          suffixIcon: toggle != null
              ? IconButton(
                  icon: Icon(obscure
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: toggle,
                )
              : null,

          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Column(
            children: [
              SizedBox(height: 60),

              Text(
                "Concert Connect",
                style: TextStyle(
                  fontSize: 32,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFFBFA054),
                ),
              ),

              SizedBox(height: 30),

              // 🔁 переключатель
              Container(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(30),
                  color: Colors.grey.shade200,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isLogin = true),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: isLogin
                                ? Colors.white
                                : Colors.transparent,
                          ),
                          child: Center(child: Text("Вход")),
                        ),
                      ),
                    ),
                    Expanded(
                      child: GestureDetector(
                        onTap: () => setState(() => isLogin = false),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 12),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(30),
                            color: !isLogin
                                ? Colors.white
                                : Colors.transparent,
                          ),
                          child: Center(child: Text("Регистрация")),
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 30),

              if (!isLogin)
                buildTextField("Имя", Icons.person, nameController),

              if (!isLogin)
                buildTextField("Возраст", Icons.cake, ageController),

              buildTextField("Email", Icons.email, emailController),

              buildTextField(
                "Пароль",
                Icons.lock,
                passwordController,
                obscure: obscurePassword,
                toggle: () {
                  setState(() {
                    obscurePassword = !obscurePassword;
                  });
                },
              ),

              if (!isLogin)
                buildTextField(
                  "Подтвердите пароль",
                  Icons.lock,
                  confirmPasswordController,
                  obscure: obscureConfirm,
                  toggle: () {
                    setState(() {
                      obscureConfirm = !obscureConfirm;
                    });
                  },
                ),

              SizedBox(height: 20),

              ElevatedButton(
                onPressed: isValid() ? handleSubmit : null,
                child: Text(isLogin ? "Войти" : "Зарегистрироваться"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}