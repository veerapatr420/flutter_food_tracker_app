import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/service/supabase_service.dart';
import 'add_food_tracker_ui.dart';

class ShowAllFoodTrackerUi extends StatefulWidget {
  const ShowAllFoodTrackerUi({super.key});

  @override
  State<ShowAllFoodTrackerUi> createState() => _ShowAllFoodTrackerUiState();
}

class _ShowAllFoodTrackerUiState extends State<ShowAllFoodTrackerUi> {
  final SupabaseService service = SupabaseService();
  List<Food> foods = [];

  void loadFoods() async {
    final data = await service.getFoods();
    print('Loaded foods: $data'); // debug เช็คข้อมูล
    setState(() {
      foods = data;
    });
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
            MaterialPageRoute(builder: (context) => const AddFoodTrackerUi()),
          );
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
          Expanded(
            child: foods.isEmpty
                ? const Center(child: Text('ไม่มีข้อมูล'))
                : ListView.builder(
                    itemCount: foods.length,
                    itemBuilder: (context, index) {
                      final item = foods[index];
                      return Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 20, vertical: 10),
                        child: ListTile(
                          onTap: () {},
                          leading: (item.foodImageUrl != null &&
                                  item.foodImageUrl!.isNotEmpty)
                              ? Image.network(
                                  item.foodImageUrl!,
                                  width: 50,
                                  height: 50,
                                  fit: BoxFit.cover,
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
                            'กี่คน: ${item.foodPerson ?? '-'}',
                          ),
                          trailing: const Icon(Icons.info, color: Colors.red),
                          tileColor: index % 2 == 0
                              ? Colors.lightBlue.shade100
                              : Colors.white,
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10)),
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
