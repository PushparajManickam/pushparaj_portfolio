import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/semantics.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'app.dart';
import 'theme/theme_controller.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Flutter Web only builds its accessibility DOM after a screen reader
  // opts in; enabling it up front exposes headings and links to everyone.
  if (kIsWeb) SemanticsBinding.instance.ensureSemantics();

  final prefs = await SharedPreferences.getInstance();
  runApp(PortfolioApp(themeController: ThemeController(prefs)));
}
