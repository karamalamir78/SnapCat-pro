import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app/theme.dart';
import 'core/filters/filter_engine.dart';
import 'features/home/home_screen.dart';
import 'features/stickers/sticker_engine.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(MultiProvider(
    providers: [
      ChangeNotifierProvider(create: (_) => FilterEngine.I),
      ChangeNotifierProvider(create: (_) => StickerController()),
    ],
    child: const CamCatApp(),
  ));
}

class CamCatApp extends StatelessWidget {
  const CamCatApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'CamCat Pro',
        debugShowCheckedModeBanner: false,
        theme: CamCatTheme.dark,
        home: const HomeScreen(),
      );
}
