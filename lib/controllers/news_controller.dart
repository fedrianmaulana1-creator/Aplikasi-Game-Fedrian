import 'package:get/get.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/news_model.dart';

class NewsController extends GetxController {
  var isLoading = true.obs;
  var newsList = <NewsModel>[].obs;
  final supabase = Supabase.instance.client;

  @override
  void onInit() {
    fetchNews();
    super.onInit();
  }

  Future<void> fetchNews() async {
    try {
      isLoading(true);
      final response = await supabase
          .from('news')
          .select()
          .order('created_at', ascending: false);

      final data = response as List<dynamic>;
      newsList.value = data.map((e) => NewsModel.fromJson(e)).toList();
    } catch (e) {
      Get.snackbar("Error", "Gagal mengambil berita: $e");
    } finally {
      isLoading(false);
    }
  }
}
