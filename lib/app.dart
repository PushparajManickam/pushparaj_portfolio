import 'package:flutter/material.dart';
import 'portfolio_page.dart';
import 'theme/portfolio_theme.dart';
import 'theme/theme_controller.dart';

class PortfolioApp extends StatelessWidget {
  const PortfolioApp({super.key, required this.themeController});
  final ThemeController themeController;

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: themeController,
        builder: (context, _) => MaterialApp(
          title: 'Pushparaj Manickam | Senior Flutter Engineer',
          debugShowCheckedModeBanner: false,
          theme: portfolioTheme(Brightness.light),
          darkTheme: portfolioTheme(Brightness.dark),
          themeMode: themeController.mode,
          themeAnimationDuration: Duration.zero,
          home: PortfolioPage(themeController: themeController),
        ),
      );
}
