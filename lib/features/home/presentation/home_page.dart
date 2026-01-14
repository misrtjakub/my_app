import 'package:flutter/material.dart';
import 'package:my_app/features/home/presentation/widgets/home_header.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(body: Center(child: HomeHeader()));
  }
}
