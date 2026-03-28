import 'dart:io';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';

class AddFoodTrackerUi extends StatefulWidget {
  const AddFoodTrackerUi({super.key});

  @override
  State<AddFoodTrackerUi> createState() => _AddFoodTrackerUiState();
}

class _AddFoodTrackerUiState extends State<AddFoodTrackerUi> {
  // Controllers
  TextEditingController foodNameCtrl = TextEditingController();
  TextEditingController foodMealCtrl = TextEditingController();
  TextEditingController foodPersonCtrl = TextEditingController();
  TextEditingController foodDuedateCtrl = TextEditingController();

  bool foodStatus = false;
  String? foodImageUrl = '';
  File? file;

  // 📸 เลือกรูป
  Future<void> pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.camera);

    if (picked != null) {
      setState(() {
        file = File(picked.path);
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
          'Food Tracker',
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
                      child: Image.file(
                        file!,
                        width: 150,
                        height: 150,
                        fit: BoxFit.cover,
                      ),
                    ),

              const SizedBox(height: 20),

              // 📝 ทำอะไร
              alignText('ทำอะไร'),
              textField(foodNameCtrl, 'เช่น ซักผ้า, ซ่อมหลอดไฟ'),

              const SizedBox(height: 20),

              // 📍 ทำที่ไหน
              alignText('ทำที่ไหน'),
              textField(foodMealCtrl, 'เช่น บ้าน, ที่ทำงาน'),

              const SizedBox(height: 20),

              // 👥 กี่คน
              alignText('ทำกันกี่คน'),
              textField(foodPersonCtrl, 'เช่น 2, 5',
                  type: TextInputType.number),

              const SizedBox(height: 20),

              // ✅ สถานะ
              alignText('ทำเสร็จหรือยัง'),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  statusButton('เสร็จแล้ว', true),
                  statusButton('ยังไม่เสร็จ', false),
                ],
              ),

              const SizedBox(height: 20),

              // 📅 วันที่
              alignText('เสร็จเมื่อไหร่'),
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
                onPressed: () {
                  // TODO: save data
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
                    foodMealCtrl.clear();
                    foodPersonCtrl.clear();
                    foodDuedateCtrl.clear();
                    foodStatus = false;
                    file = null;
                    foodImageUrl = '';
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

  Widget statusButton(String text, bool value) {
    return ElevatedButton(
      onPressed: () {
        setState(() {
          foodStatus = value;
        });
      },
      style: ElevatedButton.styleFrom(
        backgroundColor: foodStatus == value ? Colors.blue : Colors.grey,
        fixedSize: Size(
          MediaQuery.of(context).size.width * 0.35,
          50,
        ),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }

  ButtonStyle buttonStyle(Color color) {
    return ElevatedButton.styleFrom(
      backgroundColor: color,
      fixedSize: Size(MediaQuery.of(context).size.width, 50),
    );
  }
}
