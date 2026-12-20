import 'package:flutter/material.dart';

import '../core/constants/brand_constants.dart';
import 'router.dart';
import 'theme.dart';

class ByHanshiApp extends StatelessWidget {
  const ByHanshiApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: BrandConstants.siteTitle,
      debugShowCheckedModeBanner: false,
      theme: buildByHanshiTheme(),
      routerConfig: byHanshiRouter,
    );
  }
}
