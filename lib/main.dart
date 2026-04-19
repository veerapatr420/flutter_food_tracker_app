import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:flutter_food_tracker_app/view/splash_screen_Ui.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

void main() async {
  //ตั้งค่าการใช้งาน Supabase ที่จะทำงานด้วย
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://tylhnwfthfaeubqscmcs.supabase.co',
    anonKey: 'sb_publishable__fDy_k7u6BiFDTGEyMVlSw_iKcDAV3Z',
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
