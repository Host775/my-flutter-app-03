
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class AboutAuthorScreen extends StatelessWidget {
  const AboutAuthorScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircleAvatar(
              radius: 80,
              backgroundImage: AssetImage('assets/images/aur'), // Add author image to assets
            ),
            const SizedBox(height: 20),
            Text(
              'Napoleon Hill',
              style: GoogleFonts.oswald(
                fontSize: 36,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              'Author, Speaker, and Philosopher',
              style: GoogleFonts.lato(
                fontSize: 18,
                fontStyle: FontStyle.italic,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 20),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0),
              child: Text(
                'Napoleon Hill was an American self-help author. He is best known for his book "Think and Grow Rich" (1937), which is among the 10 best-selling self-help books of all time.',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 16),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
