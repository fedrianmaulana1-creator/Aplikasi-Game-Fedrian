import 'dart:io';
import 'package:app_game_fedrian/controllers/wishlist_controller.dart';
import 'package:app_game_fedrian/controllers/library_controller.dart';
import 'package:app_game_fedrian/controllers/cart_controller.dart';
import 'package:app_game_fedrian/ui/screen/login_page.dart';
import 'package:app_game_fedrian/ui/screen/main_screen.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';

class AuthController extends GetxController {
  final SupabaseClient _supabase = Supabase.instance.client;
  var isloading = false.obs;
  var userProfile = {}.obs;
  var currentUser = Rxn<User>();
  var usernameObs = ''.obs;

  final GoogleSignIn _googleSignIn = GoogleSignIn(
    serverClientId:
        '978218748579-csgfm2a4eeoeahv57sbk6viiht3hcv6l.apps.googleusercontent.com',
  );

  String get userEmail => currentUser.value?.email ?? "Email tidak ditemukan";

  String get userName =>
      userProfile['username'] ??
      currentUser.value?.userMetadata?['full_name'] ??
      currentUser.value?.email?.split('@')[0] ??
      "User";

  String get userPhoto =>
      userProfile['avatar_url'] ??
      currentUser.value?.userMetadata?['avatar_url'] ??
      "https://ui-avatars.com/api/?name=$userName";

  @override
  void onInit() {
    super.onInit();
    _supabase.auth.onAuthStateChange.listen((data) {
      currentUser.value = data.session?.user;
      if (data.session?.user != null) {
        _fetchUserData();
      }
    });
  }

  Future<void> updatePasswordSecure(String newPassword) async {
    try {
      isloading.value = true;

      await _supabase.auth.updateUser(UserAttributes(password: newPassword));

      Get.rawSnackbar(
        title: "Berhasil",
        message: "Password telah diperbarui",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.9),
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
      );
    } catch (e) {
      Get.rawSnackbar(
        title: "Gagal",
        message: e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.9),
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
      );
    } finally {
      isloading.value = false;
    }
  }

  Future<void> updateUsername(String newName) async {
    try {
      isloading.value = true;
      final userId = _supabase.auth.currentUser!.id;
      final cleanName = newName.trim();

      if (cleanName.isEmpty) {
        throw 'Username tidak boleh kosong';
      }

      await _supabase
          .from('profiles')
          .update({'username': cleanName})
          .eq('id', userId);

      await _supabase.auth.updateUser(
        UserAttributes(data: {'full_name': cleanName}),
      );

      await _fetchUserData();

      Get.rawSnackbar(
        title: "Berhasil",
        message: "Username diperbarui menjadi $cleanName",
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.green.withOpacity(0.9),
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
        duration: const Duration(seconds: 2),
      );

      Future.delayed(const Duration(seconds: 1), () => Get.back());
    } catch (e) {
      Get.rawSnackbar(
        title: "Gagal",
        message: e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.9),
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
      );
    } finally {
      isloading.value = false;
    }
  }

  Future<void> _fetchUserData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) return;

      final data = await _supabase
          .from('profiles')
          .select()
          .eq('id', user.id)
          .maybeSingle();

      if (data != null) {
        userProfile.value = data;
      } else {
        final newData = {
          'id': user.id,
          'username': userName,
          'avatar_url': userPhoto,
        };
        await _supabase.from('profiles').upsert(newData);
        userProfile.value = newData;
      }
    } catch (e) {
      print("Error fetch profile: $e");
    }
  }

  Future<void> updateEmail(String newEmail) async {
    try {
      isloading.value = true;
      await _supabase.auth.updateUser(UserAttributes(email: newEmail));

      Get.rawSnackbar(
        message: "Cek email lama & baru untuk konfirmasi perubahan.",
      );
    } catch (e) {
      Get.rawSnackbar(message: "Gagal update email: $e");
    } finally {
      isloading.value = false;
    }
  }

  Future<void> updateProfilePhoto(String filePath) async {
    try {
      isloading.value = true;
      final file = File(filePath);
      final userId = _supabase.auth.currentUser!.id;

      final fileName =
          'avatar_${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _supabase.storage
          .from('profiles')
          .upload(
            fileName,
            file,
            fileOptions: const FileOptions(cacheControl: '3600', upsert: true),
          );

      final String publicUrl = _supabase.storage
          .from('profiles')
          .getPublicUrl(fileName);

      await _supabase
          .from('profiles')
          .update({'avatar_url': publicUrl})
          .eq('id', userId);

      await _supabase.auth.updateUser(
        UserAttributes(data: {'avatar_url': publicUrl}),
      );

      await _fetchUserData();

      Get.rawSnackbar(
        title: "Berhasil",
        message: "Foto profil telah diperbarui!",
        backgroundColor: Colors.green.withOpacity(0.9),
        snackPosition: SnackPosition.TOP,
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
      );
    } catch (e) {
      print("Update Photo Error: $e");
      Get.rawSnackbar(
        title: "Gagal",
        message: "Terjadi kesalahan: $e",
        backgroundColor: Colors.red.withOpacity(0.9),
        snackPosition: SnackPosition.TOP,
      );
    } finally {
      isloading.value = false;
    }
  }

  Future<void> _fetchAllData() async {
    await Future.wait([
      if (Get.isRegistered<WishlistController>())
        Get.find<WishlistController>().fetchWishlist(),
      if (Get.isRegistered<CartController>())
        Get.find<CartController>().fetchCart(),
      if (Get.isRegistered<LibraryController>())
        Get.find<LibraryController>().fetchLibrary(),
    ]);
  }

  Future<void> login(String email, String password) async {
    try {
      isloading.value = true;

      final response = await _supabase.auth.signInWithPassword(
        email: email,
        password: password,
      );

      if (response.user != null) {
        await _fetchAllData();
        Get.offAll(() => const MainScreen());

        Get.rawSnackbar(
          title: "Login Berhasil",
          message: "Selamat datang kembali!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withOpacity(0.9),
          margin: const EdgeInsets.all(15),
          borderRadius: 10,
          duration: const Duration(seconds: 2),
        );
      }
    } on AuthException catch (e) {
      String errorMsg = "Login Gagal";

      if (e.message.contains("Invalid login credentials")) {
        errorMsg = "Email atau Password salah!";
      } else if (e.message.contains("Email not confirmed")) {
        errorMsg = "Email Anda belum dikonfirmasi.";
      } else {
        errorMsg = e.message;
      }

      Get.rawSnackbar(
        title: "Gagal Login",
        message: errorMsg,
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.redAccent.withOpacity(0.9),
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
        icon: const Icon(Icons.error_outline, color: Colors.white),
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      Get.rawSnackbar(
        title: "Terjadi Kesalahan",
        message: e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.9),
        margin: const EdgeInsets.all(15),
        borderRadius: 10,
      );
    } finally {
      isloading.value = false;
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      isloading.value = true;
      if (await _googleSignIn.isSignedIn()) await _googleSignIn.signOut();

      final googleUser = await _googleSignIn.signIn();
      if (googleUser == null) return;

      final googleAuth = await googleUser.authentication;
      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: googleAuth.idToken!,
        accessToken: googleAuth.accessToken,
      );

      if (response.user != null) {
        await _fetchAllData();
        Get.offAll(() => const MainScreen());
      }
    } catch (e) {
      Get.rawSnackbar(message: "Google Error: $e");
    } finally {
      isloading.value = false;
    }
  }

  Future<void> signUp(
    String email,
    String password,
    String username,
    String? imagePath,
  ) async {
    try {
      if (username.trim().isEmpty) {
        throw "Username wajib diisi!";
      }

      if (!GetUtils.isEmail(email)) {
        throw "Format email tidak valid! Gunakan contoh: nama@email.com";
      }

      if (password.length < 6) {
        throw "Password terlalu pendek! Minimal harus 6 karakter.";
      }

      isloading.value = true;

      final response = await _supabase.auth.signUp(
        email: email,
        password: password,
        data: {'full_name': username},
      );

      final user = response.user;
      if (user != null) {
        String? imageUrl;

        if (imagePath != null) {
          final fileName = 'avatar_${user.id}.jpg';
          await _supabase.storage
              .from('profiles')
              .upload(
                fileName,
                File(imagePath),
                fileOptions: const FileOptions(upsert: true),
              );
          imageUrl = _supabase.storage.from('profiles').getPublicUrl(fileName);
        }

        await _supabase.from('profiles').upsert({
          'id': user.id,
          'username': username,
          'avatar_url':
              imageUrl ?? "https://ui-avatars.com/api/?name=$username",
        });

        if (imageUrl != null) {
          await _supabase.auth.updateUser(
            UserAttributes(data: {'avatar_url': imageUrl}),
          );
        }

        Get.rawSnackbar(
          title: "Berhasil",
          message: "Selamat datang, $username!",
          snackPosition: SnackPosition.TOP,
          backgroundColor: Colors.green.withOpacity(0.9),
        );

        Get.offAll(() => const MainScreen());
      }
    } catch (e) {
      Get.rawSnackbar(
        title: "Gagal Daftar",
        message: e.toString(),
        snackPosition: SnackPosition.TOP,
        backgroundColor: Colors.red.withOpacity(0.9),
      );
    } finally {
      isloading.value = false;
    }
  }

  Future<void> logout() async {
    try {
      await _supabase.auth.signOut();
      await _googleSignIn.signOut();

      currentUser.value = null;

      if (Get.isRegistered<WishlistController>()) {
        final wishlist = Get.find<WishlistController>();
        wishlist.wishlistItems.clear();
        wishlist.wishlistGameIds.clear();
      }

      if (Get.isRegistered<CartController>()) {
        Get.find<CartController>().clearData();
      }

      if (Get.isRegistered<LibraryController>()) {
        Get.find<LibraryController>().clearData();
      }

      Get.offAll(() => LoginPage());

      Get.rawSnackbar(message: "Berhasil keluar akun");
    } catch (e) {
      Get.rawSnackbar(message: "Error saat logout: $e");
    }
  }
}
