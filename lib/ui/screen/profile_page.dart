import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import 'package:app_game_fedrian/controllers/auth_controller.dart';

class ProfilePage extends StatelessWidget {
  final AuthController auth = Get.find<AuthController>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController passController = TextEditingController();

  final FocusNode nameFocus = FocusNode();
  final FocusNode passFocus = FocusNode();

  final RxBool isEditingName = false.obs;
  final RxBool isEditingPass = false.obs;

  final RxBool nameHasFocus = false.obs;
  final RxBool passHasFocus = false.obs;

  static const Color steamDark = Color(0xFF171A21);
  static const Color accentBlue = Color(0xFF1A9FFF);

  ProfilePage({super.key}) {
    nameController.text = auth.userName;
    passController.text = "********";

    nameFocus.addListener(() => nameHasFocus.value = nameFocus.hasFocus);
    passFocus.addListener(() => passHasFocus.value = passFocus.hasFocus);

    ever(auth.userProfile, (_) {
      if (!isEditingName.value) nameController.text = auth.userName;
    });
  }

  Future<void> _processGlobalUpdate() async {
    try {
      if (auth.isloading.value) return;

      if (isEditingName.value) {
        if (nameController.text.trim().isEmpty) {
          _showError("Nama tidak boleh kosong!");
          return;
        }
        await auth.updateUsername(nameController.text.trim());
      }

      if (isEditingPass.value &&
          passController.text != "********" &&
          passController.text.isNotEmpty) {
        if (passController.text.length < 6) {
          _showError("Password minimal 6 karakter!");
          return;
        }
        await auth.updatePasswordSecure(passController.text.trim());
      }

      _resetFields();
    } catch (e) {
      print("Update Error: $e");
    }
  }

  void _showError(String msg) {
    Get.rawSnackbar(
      title: "Peringatan",
      message: msg,
      backgroundColor: Colors.red.withOpacity(0.9),
      snackPosition: SnackPosition.TOP,
      margin: const EdgeInsets.all(15),
      borderRadius: 10,
    );
  }

  void _resetFields() {
    FocusManager.instance.primaryFocus?.unfocus();
    isEditingName.value = false;
    isEditingPass.value = false;
    passController.text = "********";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: steamDark,
      appBar: AppBar(
        title: const Text(
          "PROFIL PENGGUNA",
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 14,
          ),
        ),
        centerTitle: true,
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
      body: Obx(() {
        bool showSaveButton = isEditingName.value || isEditingPass.value;

        return Stack(
          children: [
            Column(
              children: [
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      children: [
                        _buildAvatarSection(),
                        const SizedBox(height: 40),

                        _buildEditableTile(
                          label: "NAMA PENGGUNA",
                          hint: "Masukkan nama baru",
                          icon: Icons.person_outline_rounded,
                          controller: nameController,
                          isEditing: isEditingName,
                          focusNode: nameFocus,
                          hasFocus: nameHasFocus,
                          onChanged: (val) =>
                              isEditingName.value = val.trim() != auth.userName,
                        ),
                        const SizedBox(height: 16),

                        _buildReadOnlyTile(
                          label: "ALAMAT EMAIL",
                          value: auth.userEmail,
                          icon: Icons.email_outlined,
                        ),
                        const SizedBox(height: 16),

                        _buildEditableTile(
                          label: "KATA SANDI BARU",
                          hint: "Minimal 6 karakter",
                          icon: Icons.lock_outline_rounded,
                          controller: passController,
                          isEditing: isEditingPass,
                          focusNode: passFocus,
                          hasFocus: passHasFocus,
                          isPassword: true,
                          onChanged: (val) => isEditingPass.value =
                              val.isNotEmpty && val != "********",
                        ),
                        const SizedBox(height: 100),
                      ],
                    ),
                  ),
                ),
                if (showSaveButton) _buildBottomBar(),
              ],
            ),
            if (auth.isloading.value)
              Container(
                color: Colors.black45,
                child: const Center(
                  child: CircularProgressIndicator(color: accentBlue),
                ),
              ),
          ],
        );
      }),
    );
  }

  Widget _buildAvatarSection() {
    return Center(
      child: Stack(
        children: [
          Obx(() {
            return Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(
                  color: auth.isloading.value ? Colors.white24 : accentBlue,
                  width: 2,
                ),
              ),
              child: CircleAvatar(
                radius: 62,
                backgroundColor: steamDark,
                backgroundImage: NetworkImage(
                  "${auth.userPhoto}${auth.userPhoto.contains('?') ? '&' : '?'}t=${DateTime.now().millisecondsSinceEpoch}",
                ),
                child: auth.isloading.value
                    ? Container(
                        decoration: BoxDecoration(
                          color: Colors.black.withOpacity(0.5),
                          shape: BoxShape.circle,
                        ),
                        child: const Center(
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        ),
                      )
                    : null,
              ),
            );
          }),

          Positioned(
            bottom: 0,
            right: 0,
            child: GestureDetector(
              onTap: () => _handleImagePick(),
              child: const CircleAvatar(
                radius: 20,
                backgroundColor: accentBlue,
                child: Icon(Icons.camera_alt, color: Colors.white, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEditableTile({
    required String label,
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    required RxBool isEditing,
    required Function(String) onChanged,
    required FocusNode focusNode,
    required RxBool hasFocus,
    bool isPassword = false,
  }) {
    return Obx(
      () => AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: const Color(0xFF1B2838),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: hasFocus.value ? accentBlue : Colors.white.withOpacity(0.05),
            width: hasFocus.value ? 1.5 : 1.0,
          ),
          boxShadow: [
            BoxShadow(
              color: hasFocus.value
                  ? accentBlue.withOpacity(0.2)
                  : Colors.transparent,
              blurRadius: 12,
            ),
          ],
        ),
        child: Row(
          children: [
            Icon(icon, color: hasFocus.value ? accentBlue : Colors.white38),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: TextStyle(
                      color: hasFocus.value ? accentBlue : Colors.white38,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  TextField(
                    controller: controller,
                    focusNode: focusNode,
                    obscureText: isPassword,
                    style: const TextStyle(color: Colors.white, fontSize: 16),
                    onChanged: onChanged,
                    onTap: () {
                      if (isPassword && controller.text == "********")
                        controller.clear();
                    },
                    decoration: InputDecoration(
                      hintText: hint,
                      hintStyle: const TextStyle(
                        color: Colors.white10,
                        fontSize: 14,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: const EdgeInsets.symmetric(vertical: 4),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildReadOnlyTile({
    required String label,
    required String value,
    required IconData icon,
  }) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xFF1B2838).withOpacity(0.5),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.white10),
      ),
      child: Row(
        children: [
          Icon(icon, color: Colors.white10),
          const SizedBox(width: 16),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white24,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Text(
                value,
                style: const TextStyle(color: Colors.white38, fontSize: 16),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      color: const Color(0xFF1B2838),
      child: SafeArea(
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: _resetFields,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: Colors.white24),
                ),
                child: const Text(
                  "BATAL",
                  style: TextStyle(color: Colors.white54),
                ),
              ),
            ),
            const SizedBox(width: 15),
            Expanded(
              flex: 2,
              child: ElevatedButton(
                onPressed: _processGlobalUpdate,
                style: ElevatedButton.styleFrom(backgroundColor: accentBlue),
                child: const Text(
                  "SIMPAN PERUBAHAN",
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleImagePick() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 50,
    );
    if (image != null) await auth.updateProfilePhoto(image.path);
  }
}
