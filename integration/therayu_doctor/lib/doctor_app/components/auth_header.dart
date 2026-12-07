import 'package:flutter/material.dart';

class AuthHeader extends StatelessWidget {
  const AuthHeader({super.key});

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: 250),
      child: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/bg_wave.png'),
            fit: BoxFit.cover,
          ),
        ),
        child:
            // Logo on top
            Center(
              child: Image.asset('assets/images/therayu_logo.png', height: 60),
            ),
      ),
    );
  }
}
