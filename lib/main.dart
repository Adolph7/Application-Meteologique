import 'package:activite_acces_api/prevision_interface.dart';
import 'package:flutter/material.dart';

void main() {
  runApp(const MonAplication());
}

class MonAplication extends StatelessWidget {
  const MonAplication({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Application Météo',
      theme: ThemeData(
        primarySwatch: Colors.blue
      ),
      home: PrevisionInterface() ,
    );
  }
}
