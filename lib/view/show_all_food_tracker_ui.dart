import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/service/supabase_service.dart';
import 'add_food_tracker_ui.dart';
import 'update_delete_food_tracker_ui.dart';

class ShowAllFoodTrackerUi extends StatefulWidget {
  const ShowAllFoodTrackerUi({super.key});

  @override
  State<ShowAllFoodTrackerUi> createState() => _ShowAllFoodTrackerUiState();
}

class _ShowAllFoodTrackerUiState extends State<ShowAllFoodTrackerUi> {
  final SupabaseService service = SupabaseService();
  List<Food> foods = [];
  bool isLoading = false;

  // 🔥 โหลดข้อมูลแบบกันพัง
  Future<void> loadFoods() async {
    setState(() {
      isLoading = true;
    });

    try {
      final data = await service.getFoods();
      debugPrint('Loaded foods: $data');

      if (mounted) {
        setState(() {
          foods = data;
        });
      }
    } catch (e) {
      debugPrint('ERROR: $e');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  @override
  void initState() {
    super.initState();
    loadFoods();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text(
          'Food Tracker',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.redAccent,
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AddFoodTrackerUi(),
            ),
          );

          if (!mounted) return; // ✅ กัน error ตอนกดกลับ

          loadFoods();
        },
        child: const Icon(Icons.add, color: Colors.white),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      body: Column(
        children: [
          const SizedBox(height: 20),
          Image.asset(
            'assets/images/logo.png',
            width: 200,
            height: 200,
            fit: BoxFit.cover,
          ),
          const SizedBox(height: 20),

          // 🔄 loading
          if (isLoading)
            const Expanded(
              child: Center(child: CircularProgressIndicator()),
            )
          else
            Expanded(
              child: foods.isEmpty
                  ? const Center(child: Text('ไม่มีข้อมูล'))
                  : ListView.builder(
                      itemCount: foods.length,
                      itemBuilder: (context, index) {
                        final item = foods[index];
                        final priceText = item.foodPrice != null
                            ? item.foodPrice!.toStringAsFixed(2)
                            : '-';
                        return Padding(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 20, vertical: 10),
                          child: ListTile(
                            onTap: () async {
                              final result = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) =>
                                      UpdateDeleteFoodTrackerUi(food: item),
                                ),
                              );

                              if (!mounted) return;
                              if (result == true) {
                                loadFoods();
                              }
                            },
                            leading: (item.foodImageUrl != null &&
                                    item.foodImageUrl!.isNotEmpty)
                                ? Image.network(
                                    item.foodImageUrl!,
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                    errorBuilder: (context, error, stackTrace) {
                                      return Image.asset(
                                        'assets/images/logo.png',
                                        width: 50,
                                        height: 50,
                                        fit: BoxFit.cover,
                                      );
                                    },
                                  )
                                : Image.asset(
                                    'assets/images/logo.png',
                                    width: 50,
                                    height: 50,
                                    fit: BoxFit.cover,
                                  ),
                            title: Text(
                              'อาหาร: ${item.foodMeal ?? '-'}\n'
                              'ชื่ออาหาร: ${item.foodName ?? '-'}\n'
                              'ราคา: $priceText บาท | กี่คน: ${item.foodPerson ?? '-'}\n'
                              'วันที่: ${item.foodDate ?? '-'}',
                            ),
                            trailing: const Icon(Icons.info, color: Colors.red),
                            tileColor: index % 2 == 0
                                ? Colors.lightBlue.shade100
                                : Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        );
                      },
                    ),
            ),
        ],
      ),
    );
  }
}
