import 'package:flutter/material.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PackPing')),
      body: const SafeArea(
        child: Center(child: Text('나가기 전에, 챙겼어요?')),
      ),
    );
  }
}
