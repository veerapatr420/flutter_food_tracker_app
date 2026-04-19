import 'package:flutter/material.dart';
import 'package:flutter_food_tracker_app/view/show_all_food_tracker_ui.dart';

class SplashScreenUi extends StatefulWidget {
  const SplashScreenUi({super.key});

  @override
  State<SplashScreenUi> createState() => _SplashScreenUiState();
}

class _SplashScreenUiState extends State<SplashScreenUi> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 3), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ShowAllFoodTrackerUi(),
          ),
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.red,
      body: Stack(
        children: [
          //ชั้นที่1
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Image.asset(
                  'assets/images/logo.png',
                  width: 200,
                  height: 200,
                  fit: BoxFit.cover,
                ),
                SizedBox(
                  height: 20,
                ),
                Text(
                  'Food Tracker',
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Colors.white,
                  ),
                ),
                SizedBox(
                  height: 20,
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.fastfood, color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Icon(Icons.local_dining, color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Icon(Icons.emoji_food_beverage,
                        color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Icon(Icons.lunch_dining, color: Colors.white, size: 30),
                    SizedBox(width: 10),
                    Icon(Icons.restaurant, color: Colors.white, size: 30),
                  ],
                ),
                SizedBox(
                  height: 20,
                ),
                CircularProgressIndicator(
                  color: Colors.white,
                )
              ],
            ),
          ),
          //ชั้นที่ 2
          Center(
              child: Column(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              Text(
                'Create By Veerapatr Poo.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade100,
                ),
              ),
              Text(
                'Southeast Asia University.',
                style: TextStyle(
                  fontSize: 16,
                  color: Colors.grey.shade200,
                ),
              ),
              SizedBox(
                height: 50,
              ),
            ],
          ))
        ],
      ),
    );
  }
}
