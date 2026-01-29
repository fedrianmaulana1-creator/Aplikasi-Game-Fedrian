import 'package:app_game_fedrian/ui/screen/register_page.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:app_game_fedrian/controllers/auth_controller.dart';

class LoginPage extends StatelessWidget {
  final AuthController authController = Get.put(AuthController());
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  final FocusNode emailFocus = FocusNode();
  final FocusNode passFocus = FocusNode();

  final RxBool emailHasFocus = false.obs;
  final RxBool passHasFocus = false.obs;

  final RxnString emailError = RxnString();
  final RxnString passError = RxnString();

  LoginPage({super.key}) {
    emailFocus.addListener(() => emailHasFocus.value = emailFocus.hasFocus);
    passFocus.addListener(() => passHasFocus.value = passFocus.hasFocus);
  }

  void _validateAndLogin() {
    emailError.value = null;
    passError.value = null;

    if (emailController.text.isEmpty) {
      emailError.value = "Email tidak boleh kosong";
    } else if (!GetUtils.isEmail(emailController.text)) {
      emailError.value = "Format email tidak valid";
    }

    if (passwordController.text.isEmpty) {
      passError.value = "kata sandi tidak boleh kosong";
    } else if (passwordController.text.length < 6) {
      passError.value = "Kata sandi minimal 6 karakter";
    }

    if (emailError.value == null && passError.value == null) {
      authController.login(
        emailController.text.trim(),
        passwordController.text.trim(),
      );
    } else {
      Get.snackbar(
        "LOGIN GAGAL",
        "Silakan periksa kembali data yang Anda masukkan.",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent.withOpacity(0.9),
        colorText: Colors.white,
        margin: const EdgeInsets.all(15),
        borderRadius: 12,
        icon: const Icon(Icons.error_outline, color: Colors.white),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color steamDark = Color(0xFF171A21);
    const Color accentBlue = Color(0xFF1A9FFF);

    return Scaffold(
      backgroundColor: steamDark,
      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Column(
                  children: [
                    const Text(
                      "FENRYS STORE",
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 32,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 4,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "LOGIN KE AKUN ANDA",
                      style: TextStyle(
                        color: accentBlue.withOpacity(0.8),
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 3,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 50),

              _buildLabel("ALAMAT EMAIL"),
              _buildAnimatedBoxField(
                controller: emailController,
                focusNode: emailFocus,
                hasFocus: emailHasFocus,
                errorText: emailError,
                hint: "Masukkan email Anda",
                icon: Icons.email_outlined,
              ),

              const SizedBox(height: 25),

              _buildLabel("KATA SANDI"),
              _buildAnimatedBoxField(
                controller: passwordController,
                focusNode: passFocus,
                hasFocus: passHasFocus,
                errorText: passError,
                hint: "Masukkan kata sandi Anda",
                icon: Icons.lock_outline_rounded,
                isPassword: true,
              ),

              const SizedBox(height: 40),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: Obx(
                  () => ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: accentBlue,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      elevation: 8,
                    ),
                    onPressed: authController.isloading.value
                        ? null
                        : _validateAndLogin,
                    child: authController.isloading.value
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              color: Colors.white,
                              strokeWidth: 2,
                            ),
                          )
                        : const Text(
                            "LOGIN",
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 2,
                            ),
                          ),
                  ),
                ),
              ),

              const SizedBox(height: 25),
              _buildDivider(),
              const SizedBox(height: 25),

              SizedBox(
                width: double.infinity,
                height: 55,
                child: OutlinedButton.icon(
                  style: OutlinedButton.styleFrom(
                    side: const BorderSide(color: Colors.white10),
                    backgroundColor: const Color(0xFF1B2838).withOpacity(0.5),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Image.asset(
                    'assets/images/google_logo.jpg',
                    width: 22,
                    errorBuilder: (context, error, stackTrace) =>
                        const Icon(Icons.g_mobiledata, color: Colors.white),
                  ),
                  label: const Text(
                    "LOGIN DENGAN GOOGLE",
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 11,
                    ),
                  ),
                  onPressed: () => authController.signInWithGoogle(),
                ),
              ),

              const SizedBox(height: 40),
              Center(
                child: TextButton(
                  onPressed: () => Get.to(() => RegisterPage()),
                  child: RichText(
                    text: TextSpan(
                      text: "Belum punya akun? ",
                      style: const TextStyle(
                        color: Colors.white38,
                        fontSize: 14,
                      ),
                      children: [
                        TextSpan(
                          text: "Daftar Sekarang",
                          style: TextStyle(
                            color: accentBlue,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Text(
        text,
        style: const TextStyle(
          color: Color(0xFF1A9FFF),
          fontSize: 11,
          fontWeight: FontWeight.bold,
          letterSpacing: 1.2,
        ),
      ),
    );
  }

  Widget _buildAnimatedBoxField({
    required TextEditingController controller,
    required FocusNode focusNode,
    required RxBool hasFocus,
    required RxnString errorText,
    required String hint,
    required IconData icon,
    bool isPassword = false,
  }) {
    return Obx(() {
      Color borderColor;
      if (hasFocus.value) {
        borderColor = const Color(0xFF1A9FFF);
      } else if (errorText.value != null) {
        borderColor = Colors.redAccent;
      } else {
        borderColor = Colors.white.withOpacity(0.05);
      }

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 300),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              color: const Color(0xFF1B2838),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: borderColor,
                width: (hasFocus.value || errorText.value != null) ? 1.5 : 1.0,
              ),
            ),
            child: Row(
              children: [
                Icon(icon, color: borderColor),
                const SizedBox(width: 16),
                Expanded(
                  child: TextField(
                    controller: controller,
                    focusNode: focusNode,
                    obscureText: isPassword,
                    onChanged: (_) => errorText.value = null,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    cursorColor: const Color(0xFF1A9FFF),
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(
                        color: Colors.white10,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      contentPadding: const EdgeInsets.symmetric(vertical: 16),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (errorText.value != null)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 8),
              child: Text(
                errorText.value!,
                style: const TextStyle(color: Colors.redAccent, fontSize: 11),
              ),
            ),
        ],
      );
    });
  }

  Widget _buildDivider() {
    return Row(
      children: [
        Expanded(child: Divider(color: Colors.white.withOpacity(0.05))),
        const Padding(
          padding: EdgeInsets.symmetric(horizontal: 16),
          child: Text(
            "ATAU",
            style: TextStyle(color: Colors.white24, fontSize: 10),
          ),
        ),
        Expanded(child: Divider(color: Colors.white.withOpacity(0.05))),
      ],
    );
  }
}
