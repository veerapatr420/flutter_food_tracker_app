import 'dart:io';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SupabaseService {
  final supabase = Supabase.instance.client;

  // 🍔 ดึงข้อมูลทั้งหมด
  Future<List<Food>> getFoods() async {
    final response = await supabase
        .from('food_tracker_tb')
        .select()
        .order('id', ascending: false);

    // 🔍 debug
    print('Supabase response: $response');

    // ตรวจสอบว่ามีข้อมูลหรือเปล่า
    if (response == null) return [];

    // Supabase ส่ง List<dynamic> มา map ให้เป็น Food
    final List<Food> foods = (response as List<dynamic>)
        .map((item) => Food.fromJson(item as Map<String, dynamic>))
        .toList();

    return foods;
  }

  // 📸 อัปโหลดรูป
  Future<String> uploadFile(File file) async {
    final fileName =
        '${DateTime.now().millisecondsSinceEpoch}_${file.path.split('/').last}';

    await supabase.storage.from('food_tracker_bk').upload(fileName, file);

    final imageUrl =
        supabase.storage.from('food_tracker_bk').getPublicUrl(fileName);

    return imageUrl;
  }

  // ➕ เพิ่มข้อมูล
  Future<void> insertFood(Food food) async {
    await supabase.from('food_tracker_tb').insert(food.toJson());
  }

  // ✏️ แก้ไขข้อมูล
  Future<void> updateFood(Food food) async {
    if (food.id == null) throw Exception('Food id is null');
    await supabase
        .from('food_tracker_tb')
        .update(food.toJson())
        .eq('id', food.id!);
  }

  // ❌ ลบข้อมูล
  Future<void> deleteFood(int id) async {
    await supabase.from('food_tracker_tb').delete().eq('id', id);
  }
}
