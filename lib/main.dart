import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_food_tracker_app/view/splash_screen_Ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  //ตั้งค่าการใช้งาน Supabase ที่จะทำงานด้วย
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://tylhnwfthfaeubqscmcs.supabase.co',
    anonKey:
        'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InR5bGhud2Z0aGZhZXVicXNjbWNzIiwicm9sZSI6ImFub24iLCJpYXQiOjE3NzQ2OTM0ODcsImV4cCI6MjA5MDI2OTQ4N30.FFabJf2HSz3MbxSezGy1izVoHVa74M7rQNyt8Ou2qdU',
  );
  runApp(const FlutterTaskV1App());
}

class FlutterTaskV1App extends StatefulWidget {
  const FlutterTaskV1App({super.key});

  @override
  State<FlutterTaskV1App> createState() => _FlutterTaskV1AppState();
}

class _FlutterTaskV1AppState extends State<FlutterTaskV1App> {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: SplashScreenUi(),
      theme: ThemeData(
        textTheme: GoogleFonts.poppinsTextTheme(
          Theme.of(context).textTheme,
        ),
      ),
    );
  }
}
