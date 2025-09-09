import 'package:flutter/material.dart';
import 'campus_map_screen.dart';
import '../services/user_preferences_service.dart';

class WelcomeScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFF2E7D32), // Dark green (top left)
              Color(0xFF388E3C), // Light green (bottom right)
            ],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              // Top section with logo
              Expanded(
                flex: 2,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // ISU-E Logo
                      Image.asset(
                        'assets/app_icon.png',
                        width: 120,
                        height: 120,
                        fit: BoxFit.contain,
                      ),
                      SizedBox(height: 40),
                      
                      // Welcome text
                      Text(
                        'WELCOME TO',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 25,
                          fontWeight: FontWeight.w700,
                          letterSpacing: 1.2,
                          height: 1.0,
                        ),
                      ),
                      
                      // Main title
                      Text(
                        'ISU-E MAP',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 55,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.0,
                          height: 0.9,
                        ),
                      ),
                      
                      // Tagline
                      Text(
                        'Explore your campus with ease',
                        style: TextStyle(
                          color: Colors.white60,
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w400,
                          height: 1.0,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              
              // Bottom section with Get Started button
              Expanded(
                flex: 1,
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      // Get Started button
                      GestureDetector(
                        onTap: () async {
                          // Mark first-time experience as completed
                          await UserPreferencesService.setFirstTimeCompleted();
                          
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute(
                              builder: (context) => CampusMapScreen(),
                            ),
                          );
                        },
                        child: Column(
                          children: [
                            // White circle with green arrow
                            Container(
                              width: 60,
                              height: 60,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Color(0xFF1B5E20),
                                  width: 2,
                                ),
                              ),
                              child: Icon(
                                Icons.arrow_forward,
                                color: Color(0xFF1B5E20),
                                size: 30,
                              ),
                            ),
                            SizedBox(height: 16),
                            
                            // Get Started text
                            Text(
                              'Get Started',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 18,
                                fontWeight: FontWeight.w500,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
