import 'package:flutter/material.dart';
import 'package:skill_finder/screens/auth_screen.dart';
import '../components/custom_button.dart';
import '../utils/custom_colors.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Column(
          children: [
            Stack(
              children: [
                Image(
                  image: const AssetImage('assets/images/homescreen.png'),
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: screenHeight * 0.45, 
                ),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    height: 120,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.white.withOpacity(0.0),
                          Colors.white,
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            
            
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24.0), 
              child: Column(
                children: [
                  const SizedBox(height: 10),
                  const Text(
                    'Find and hire local service providers',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.black87,
                      fontSize: 32, 
                      fontWeight: FontWeight.bold,
                      height: 1.2, 
                      letterSpacing: -0.5, 
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Connect with skilled professionals for all your home service needs in one place.',
                    style: TextStyle(
                      color: Colors.grey.shade600,
                      fontSize: 16,
                      height: 1.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 40),
                  
                  CustomButton(
                    buttonColor: CustomColors.primaryColor,
                    text: 'Sign Up',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (context) => const AuthScreen()),
                      );
                    },
                  ),
                  const SizedBox(height: 16),
                  
                  CustomButton(
                    buttonColor: Colors.grey.shade100, 
                    text: 'Log in',
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (context) => const AuthScreen(authScreenType: 'signin'),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 40),

                  // Terms and Privacy 
                  RichText(
                    textAlign: TextAlign.center,
                    text: TextSpan(
                      style: TextStyle(
                        color: Colors.grey.shade500,
                        fontSize: 13,
                        height: 1.5,
                      ),
                      children: [
                        const TextSpan(text: 'By continuing you agree to our\n'),
                        TextSpan(
                          text: 'Terms of Service',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const TextSpan(text: ' and '),
                        TextSpan(
                          text: 'Privacy Policy',
                          style: TextStyle(
                            color: Colors.grey.shade800,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 30), 
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}