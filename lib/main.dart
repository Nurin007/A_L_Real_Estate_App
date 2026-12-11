import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'app.dart';
import 'data/real_estate_store.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => RealEstateStore(),
      child: const RealEstateApp(),
    ),
  );
}
