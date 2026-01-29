import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_game_fedrian/controllers/auth_controller.dart';

class RegisterPage extends StatelessWidget {
  final AuthController authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();

  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController usernameController = TextEditingController();

  final RxnString selectedImagePath = RxnString();

  RegisterPage({super.key});

  Future<void> _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (image != null) {
      selectedImagePath.value = image.path;
    }
  }

  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      authController.signUp(
        emailController.text.trim(),
        passwordController.text.trim(),
        usernameController.text.trim(),
        selectedImagePath.value,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color steamDark = Color(0xFF171A21);
    const Color accentBlue = Color(0xFF1A9FFF);
    const Color itemBg = Color(0xFF1B2838);

    return Scaffold(
      backgroundColor: steamDark,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(
            Icons.arrow_back_ios_new,
            color: Colors.white,
            size: 20,
          ),
          onPressed: () => Get.back(),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24.0),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  "BUAT AKUN",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 28,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.5,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Bergabunglah dengan Fenrys Store sekarang.",
                  style: TextStyle(
                    color: Colors.white.withOpacity(0.5),
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 30),

                Center(
                  child: GestureDetector(
                    onTap: _pickImage,
                    child: Obx(
                      () => Stack(
                        children: [
                          CircleAvatar(
                            radius: 55,
                            backgroundColor: accentBlue,
                            child: CircleAvatar(
                              radius: 52,
                              backgroundColor: itemBg,
                              backgroundImage: selectedImagePath.value != null
                                  ? FileImage(File(selectedImagePath.value!))
                                  : null,
                              child: selectedImagePath.value == null
                                  ? const Icon(
                                      Icons.person_add_alt_1_outlined,
                                      color: Colors.white24,
                                      size: 40,
                                    )
                                  : null,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: CircleAvatar(
                              radius: 18,
                              backgroundColor: accentBlue,
                              child: Icon(
                                selectedImagePath.value == null
                                    ? Icons.add
                                    : Icons.edit,
                                color: Colors.white,
                                size: 18,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 30),

                _buildLabel("NAMA PENGGUNA"),
                _buildTextField(
                  controller: usernameController,
                  isPassword: false,
                  icon: Icons.person_outline_rounded,
                  hint: "Contoh: FenrysGamer",
                  validator: (value) => (value == null || value.isEmpty)
                      ? "Nama pengguna wajib diisi"
                      : null,
                ),
                const SizedBox(height: 20),

                _buildLabel("ALAMAT EMAIL"),
                _buildTextField(
                  controller: emailController,
                  isPassword: false,
                  icon: Icons.email_outlined,
                  hint: "Epic@email.com",
                  keyboardType: TextInputType.emailAddress,
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Email tidak boleh kosong";
                    if (!GetUtils.isEmail(value))
                      return "Format email tidak valid";
                    return null;
                  },
                ),
                const SizedBox(height: 20),

                _buildLabel("KATA SANDI"),
                _buildTextField(
                  controller: passwordController,
                  isPassword: true,
                  icon: Icons.lock_outline_rounded,
                  hint: "••••••••",
                  validator: (value) {
                    if (value == null || value.isEmpty)
                      return "Kata sandi tidak boleh kosong";
                    if (value.length < 6)
                      return "Kata sandi minimal 6 karakter";
                    return null;
                  },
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
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      onPressed: authController.isloading.value
                          ? null
                          : _submitForm,
                      child: authController.isloading.value
                          ? const CircularProgressIndicator(color: Colors.white)
                          : const Text(
                              "DAFTAR SEKARANG",
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                letterSpacing: 2,
                              ),
                            ),
                    ),
                  ),
                ),

                const SizedBox(height: 20),
                Center(
                  child: Text(
                    "ATAU",
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 12,
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 55,
                  child: OutlinedButton.icon(
                    style: OutlinedButton.styleFrom(
                      side: const BorderSide(color: Colors.white10),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      backgroundColor: const Color(0xFF1B2838),
                    ),
                    icon: Image.asset(
                      'assets/images/google_logo.jpg',
                      width: 22,
                    ),
                    label: const Text(
                      "DAFTAR DENGAN GOOGLE",
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    onPressed: () => authController.signInWithGoogle(),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10.0, left: 4),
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

  Widget _buildTextField({
    required TextEditingController controller,
    required bool isPassword,
    required IconData icon,
    required String hint,
    TextInputType? keyboardType,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: isPassword,
      keyboardType: keyboardType,
      validator: validator,
      style: const TextStyle(color: Colors.white, fontSize: 15),
      decoration: InputDecoration(
        filled: true,
        fillColor: const Color(0xFF1B2838),
        contentPadding: const EdgeInsets.symmetric(vertical: 18),
        prefixIcon: Icon(icon, color: Colors.white24, size: 20),
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white10, fontSize: 14),
        errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 12),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide.none,
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1A9FFF), width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Colors.redAccent, width: 1.0),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: const BorderSide(color: Color(0xFF1A9FFF), width: 1.5),
        ),
      ),
    );
  }
}
