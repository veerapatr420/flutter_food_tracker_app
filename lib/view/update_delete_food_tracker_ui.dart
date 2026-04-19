import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/models/food.dart';
import 'package:flutter_food_tracker_app/service/supabase_service.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';

class UpdateDeleteFoodTrackerUi extends StatefulWidget {
  final Food food;

  const UpdateDeleteFoodTrackerUi({super.key, required this.food});

  @override
  State<UpdateDeleteFoodTrackerUi> createState() =>
      _UpdateDeleteFoodTrackerUiState();
}

class _UpdateDeleteFoodTrackerUiState extends State<UpdateDeleteFoodTrackerUi> {
  final SupabaseService service = SupabaseService();

  late final TextEditingController foodNameCtrl;
  late final TextEditingController foodPriceCtrl;
  late final TextEditingController foodPersonCtrl;
  late final TextEditingController foodDuedateCtrl;

  static const List<String> mealOptions = ['เช้า', 'กลางวัน', 'เย็น', 'ว่าง'];
  String selectedMeal = 'เช้า';
  XFile? newImageFile;
  String? currentImageUrl;
  DateTime? selectedDate;
  bool isProcessing = false;

  @override
  void initState() {
    super.initState();
    foodNameCtrl = TextEditingController(text: widget.food.foodName ?? '');
    foodPriceCtrl = TextEditingController(
      text: widget.food.foodPrice?.toString() ?? '',
    );
    foodPersonCtrl = TextEditingController(
      text: widget.food.foodPerson?.toString() ?? '',
    );
    foodDuedateCtrl = TextEditingController(text: widget.food.foodDate ?? '');
    currentImageUrl = widget.food.foodImageUrl;
    selectedMeal = mealOptions.contains(widget.food.foodMeal)
        ? widget.food.foodMeal!
        : 'เช้า';

    final parsedDate = DateTime.tryParse(widget.food.foodDate ?? '');
    if (parsedDate != null) {
      selectedDate = parsedDate;
      foodDuedateCtrl.text = DateFormat('yyyy-MM-dd').format(parsedDate);
    }
  }

  @override
  void dispose() {
    foodNameCtrl.dispose();
    foodPriceCtrl.dispose();
    foodPersonCtrl.dispose();
    foodDuedateCtrl.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);

    if (picked != null) {
      setState(() {
        newImageFile = picked;
      });
    }
  }

  Future<void> pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate ?? DateTime.now(),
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

  Future<void> onSave() async {
    if (isProcessing) return;

    final foodName = foodNameCtrl.text.trim();
    final foodPriceText = foodPriceCtrl.text.trim();
    final foodPersonText = foodPersonCtrl.text.trim();
    final foodDate = foodDuedateCtrl.text.trim();

    if (foodName.isEmpty || foodDate.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('กรอกข้อมูลให้ครบ: กินอะไร และวันที่'),
        ),
      );
      return;
    }

    final priceValue = parsePrice(foodPriceText);
    if (foodPriceText.isNotEmpty && priceValue == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ราคาต้องเป็นตัวเลขเท่านั้น'),
        ),
      );
      return;
    }

    if (foodPersonText.isNotEmpty && int.tryParse(foodPersonText) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('จำนวนคนต้องเป็นตัวเลขเท่านั้น'),
        ),
      );
      return;
    }

    if (widget.food.id == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('ไม่พบรหัสข้อมูลสำหรับแก้ไข'),
        ),
      );
      return;
    }

    setState(() {
      isProcessing = true;
    });

    try {
      String? imageUrl = currentImageUrl;
      if (newImageFile != null) {
        final bytes = await newImageFile!.readAsBytes();
        final fileName =
            '${DateTime.now().millisecondsSinceEpoch}_${newImageFile!.name}';
        imageUrl = await service.uploadFile(fileName, bytes);
      }

      final updatedFood = Food(
        id: widget.food.id,
        foodName: foodName,
        foodMeal: selectedMeal,
        foodPrice: priceValue,
        foodPerson: int.tryParse(foodPersonText),
        foodDate: foodDate,
        foodImageUrl: (imageUrl ?? '').trim().isEmpty ? null : imageUrl,
      );

      await service.updateFood(updatedFood);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  Future<void> onDelete() async {
    if (isProcessing || widget.food.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('ยืนยันการลบ'),
          content: const Text('ต้องการลบข้อมูลนี้ใช่หรือไม่?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('ยกเลิก'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('ลบ'),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      isProcessing = true;
    });

    try {
      await service.deleteFood(widget.food.id!);

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    } finally {
      if (mounted) {
        setState(() {
          isProcessing = false;
        });
      }
    }
  }

  Widget buildImagePreview() {
    if (newImageFile != null) {
      if (kIsWeb) {
        return Image.network(
          newImageFile!.path,
          width: 150,
          height: 150,
          fit: BoxFit.cover,
        );
      }

      return Image.file(
        File(newImageFile!.path),
        width: 150,
        height: 150,
        fit: BoxFit.cover,
      );
    }

    if (currentImageUrl != null && currentImageUrl!.isNotEmpty) {
      return Image.network(
        currentImageUrl!,
        width: 150,
        height: 150,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return Icon(
            Icons.add_a_photo_rounded,
            size: 150,
            color: Colors.grey[300],
          );
        },
      );
    }

    return Icon(
      Icons.add_a_photo_rounded,
      size: 150,
      color: Colors.grey[300],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.redAccent,
        title: const Text(
          'Food Tracker (แก้ไข/ลบ)',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Colors.white,
          ),
        ),
        centerTitle: true,
        leading: IconButton(
          onPressed: isProcessing ? null : () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding:
              const EdgeInsets.only(top: 30, left: 45, right: 45, bottom: 50),
          child: Column(
            children: [
              InkWell(
                onTap: isProcessing ? null : pickImage,
                child: buildImagePreview(),
              ),
              const SizedBox(height: 20),
              alignText('กินอะไร'),
              textField(foodNameCtrl, 'เช่น KFC, Pizza'),
              const SizedBox(height: 20),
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
              alignText('กินไปเท่าไหร่'),
              textField(
                foodPriceCtrl,
                'เช่น 299.50',
                type: const TextInputType.numberWithOptions(decimal: true),
              ),
              const SizedBox(height: 20),
              alignText('กินกันกี่คน'),
              textField(
                foodPersonCtrl,
                'เช่น 3',
                type: TextInputType.number,
              ),
              const SizedBox(height: 20),
              alignText('กินไปวันไหน'),
              TextField(
                controller: foodDuedateCtrl,
                readOnly: true,
                decoration: inputStyle('เช่น 2020-01-31').copyWith(
                  suffixIcon: const Icon(Icons.calendar_today),
                ),
                onTap: isProcessing ? null : pickDate,
              ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: isProcessing ? null : onSave,
                style: buttonStyle(Colors.green),
                child: isProcessing
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'บันทึกแก้ไข',
                        style: TextStyle(color: Colors.white),
                      ),
              ),
              const SizedBox(height: 10),
              ElevatedButton(
                onPressed: isProcessing ? null : onDelete,
                style: buttonStyle(Colors.red),
                child: const Text(
                  'ลบข้อมูล',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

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

  Widget mealButton(String meal) {
    return ElevatedButton(
      onPressed: () {
        if (isProcessing) return;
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

  InputDecoration inputStyle(String hint) {
    return InputDecoration(
      hintText: hint,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(5),
      ),
    );
  }

  ButtonStyle buttonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      fixedSize: Size(MediaQuery.of(context).size.width, 50),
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
}
