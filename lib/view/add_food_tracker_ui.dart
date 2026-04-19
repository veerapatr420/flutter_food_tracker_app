import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/service/supabase_service.dart';

class AddFoodTrackerUi extends StatefulWidget {
  const AddFoodTrackerUi({super.key});

  @override
  State<AddFoodTrackerUi> createState() => _AddFoodTrackerUiState();
}

class _AddFoodTrackerUiState extends State<AddFoodTrackerUi> {
  // Controllers
  TextEditingController foodNameCtrl = TextEditingController();
  TextEditingController foodPriceCtrl = TextEditingController();
  TextEditingController foodPersonCtrl = TextEditingController();
  TextEditingController foodDuedateCtrl = TextEditingController();

  String selectedMeal = 'เช้า';
  static const List<String> mealOptions = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];
  XFile? file;

  @override
  void dispose() {
    foodNameCtrl.dispose();
    foodPriceCtrl.dispose();
    foodPersonCtrl.dispose();
    foodDuedateCtrl.dispose();
    super.dispose();
  }

  // 📸 เลือกรูป
  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);

    if (picked != null) {
      setState(() {
        file = picked;
      });
    }
  }

  // 📅 เลือกวันที่
  DateTime? selectedDate;

  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        selectedDate = picked;
        foodDuedateCtrl.text = DateFormat('yyyy-MM-dd').format(picked);
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.blueAccent,
        title: const Text(
          'Food Tracker (เพิ่ม)',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding:
              const EdgeInsets.only(top: 30, left: 45, right: 45, bottom: 50),
          child: Column(
            children: [
              // 📸 รูปภาพ
              file == null
                  ? InkWell(
                      onTap: pickImage,
                      child: Icon(
                        Icons.add_a_photo_rounded,
                        size: 150,
                        color: Colors.grey[300],
                      ),
                    )
                  : InkWell(
                      onTap: pickImage,
                      child: kIsWeb
                          ? Image.network(
                              file!.path,
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            )
                          : Image.file(
                              File(file!.path),
                              width: 150,
                              height: 150,
                              fit: BoxFit.cover,
                            ),
                    ),

              const SizedBox(height: 20),

              // 📝 กินอะไร
              alignText('กินอะไร'),
              textField(foodNameCtrl, 'เช่น KFC, Pizza'),

              const SizedBox(height: 20),

              // 🍱 กินมื้อไหน
              alignText('กินมื้อไหน'),
              Row(
                children: [
                  for (var i = 0; i < mealOptions.length; i++) ...[
                    Expanded(child: mealButton(mealOptions[i])),
                    if (i != mealOptions.length - 1) const SizedBox(width: 8),
                  ],
                ],
              ),

              const SizedBox(height: 20),

              // 💸 กินไปเท่าไหร่
              alignText('กินไปเท่าไหร่'),
              textField(
                foodPriceCtrl,
                'เช่น 299.50',
                type: const TextInputType.numberWithOptions(decimal: true),
              ),

              const SizedBox(height: 20),

              // 👥 กินกันกี่คน
              alignText('กินกันกี่คน'),
              textField(foodPersonCtrl, 'เช่น 3', type: TextInputType.number),

              const SizedBox(height: 20),

              // 📅 กินไปวันไหน
              alignText('กินไปวันไหน'),
              TextField(
                controller: foodDuedateCtrl,
                readOnly: true,
                decoration: inputStyle('เช่น 2020-01-31').copyWith(
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                onTap: pickDate,
              ),

              const SizedBox(height: 20),

              // 💾 บันทึก
              ElevatedButton(
                onPressed: () async {
                  final foodName = foodNameCtrl.text.trim();
                  final foodPriceText = foodPriceCtrl.text.trim();
                  final foodPersonText = foodPersonCtrl.text.trim();
                  final foodDate = foodDuedateCtrl.text.trim();

                  if (foodName.isEmpty || foodDate.isEmpty) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('กรอกข้อมูลให้ครบ: กินอะไร และวันที่'),
                        ),
                      );
                    }
                    return;
                  }

                  final priceValue = parsePrice(foodPriceText);
                  if (foodPriceText.isNotEmpty && priceValue == null) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('ราคาต้องเป็นตัวเลขเท่านั้น'),
                        ),
                      );
                    }
                    return;
                  }

                  if (foodPersonText.isNotEmpty &&
                      int.tryParse(foodPersonText) == null) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('จำนวนคนต้องเป็นตัวเลขเท่านั้น'),
                        ),
                      );
                    }
                    return;
                  }

                  try {
                    String imageUrl = '';
                    if (file != null) {
                      final bytes = await file!.readAsBytes();
                      final fileName =
                          '${DateTime.now().millisecondsSinceEpoch}_${file!.name}';
                      imageUrl =
                          await SupabaseService().uploadFile(fileName, bytes);
                    }

                    final newFood = Food(
                      foodName: foodName,
                      foodMeal: selectedMeal,
                      foodPrice: priceValue,
                      foodPerson: int.tryParse(foodPersonText),
                      foodDate: foodDate,
                      foodImageUrl: imageUrl.isNotEmpty ? imageUrl : null,
                    );

                    await SupabaseService().insertFood(newFood);
                    if (context.mounted) {
                      Navigator.pop(context, true); // กลับไปหน้าเดิม
                    }
                  } catch (e) {
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('Error: $e')),
                      );
                    }
                  }
                },
                style: buttonStyle(Colors.green),
                child:
                    const Text('บันทึก', style: TextStyle(color: Colors.white)),
              ),

              const SizedBox(height: 10),

              // ❌ ยกเลิก
              ElevatedButton(
                onPressed: () {
                  setState(() {
                    foodNameCtrl.clear();
                    foodPriceCtrl.clear();
                    foodPersonCtrl.clear();
                    foodDuedateCtrl.clear();
                    selectedMeal = 'เช้า';
                    file = null;
                  });
                },
                style: buttonStyle(Colors.red),
                child:
                    const Text('ยกเลิก', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // 🔧 widget helper
  Widget alignText(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(text, style: const TextStyle(fontSize: 18)),
    );
  }

  Widget textField(TextEditingController ctrl, String hint,
      {TextInputType type = TextInputType.text}) {
    return TextField(
      controller: ctrl,
      keyboardType: type,
      decoration: inputStyle(hint),
    );
  }

  InputDecoration inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }

  Widget mealButton(String meal) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          selectedMeal = meal;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: selectedMeal == meal ? Colors.green : Colors.grey,
        minimumSize: const Size(0, 42),
        padding: const EdgeInsets.symmetric(horizontal: 4),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Text(meal, style: const TextStyle(color: Colors.white)),
      ),
    );
  }

  double? parsePrice(String text) {
    if (text.trim().isEmpty) return null;
    var normalized = text.trim();
    if (normalized.contains(',') && !normalized.contains('.')) {
      normalized = normalized.replaceAll(',', '.');
    } else {
      normalized = normalized.replaceAll(',', '');
    }
    return double.tryParse(normalized);
  }

  ButtonStyle buttonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      fixedSize: Size(MediaQuery.of(context).size.width, 50),
    );
  }
}
