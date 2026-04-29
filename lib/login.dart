// Brings in the core Flutter tools to build the visual screen (colors, buttons, text)
import 'package:flutter/material.dart';
// Brings in the Firebase Authentication tool to verify emails and passwords safely
import 'package:firebase_auth/firebase_auth.dart';
// Links to your Registration page so new users can create an account
import 'register.dart';
// Links to your Main Dashboard (1stPage.dart) where the user goes after logging in
import '1stPage.dart';

// We use a StatefulWidget because the screen needs to change dynamically
// (e.g., showing a loading circle while verifying the password).
class LoginPage extends StatefulWidget {
  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  // Controllers are like invisible "buckets" that collect and hold exactly what the user types into the text boxes.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // ---------------------------------------------------------
  // 1. THE LOGIN LOGIC (Talking to Firebase)
  // ---------------------------------------------------------
  void signIn() async {
    // Step A: Immediately show a loading circle so the user knows the app is "thinking"
    showDialog(
        context: context,
        builder: (context) {
          return Center(child: CircularProgressIndicator(color: Color(0xFFF4D03F))); // Gold loading spinner
        });

    // Step B: TRY to log the user in using Google's secure servers
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailController.text.trim(), // Grabs the email and removes any accidental spaces (.trim)
        password: _passwordController.text.trim(), // Grabs the password
      );

      // Step C: If the login is SUCCESSFUL...
      Navigator.pop(context); // 1. Close the loading circle
      // 2. Destroy the login page and securely push the user to the Main Dashboard (SmartTabungHome)
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SmartTabungHome()));

    } on FirebaseAuthException catch (e) {
      // Step D: If the login FAILS (wrong password, fake email)...
      Navigator.pop(context); // 1. Close the loading circle
      // 2. Trigger our custom error message pop-up and show Firebase's exact error reason (e.message)
      showErrorMessage(e.message ?? "An error occurred");
    }
  }

  // ---------------------------------------------------------
  // 2. THE ERROR POP-UP DESIGN
  // ---------------------------------------------------------
  void showErrorMessage(String message) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: Colors.white, // Clean white background for the error
          title: Text('Login Error', style: TextStyle(color: Color(0xFF0D4D3D), fontWeight: FontWeight.bold)),
          content: Text(message, style: TextStyle(color: Colors.black87)), // Displays the exact reason they failed
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), // Closes the error box when they click "OK"
                child: Text('OK', style: TextStyle(color: Color(0xFF0D4D3D), fontWeight: FontWeight.bold)))
          ],
        );
      },
    );
  }

  // ---------------------------------------------------------
  // 3. MEMORY MANAGEMENT
  // ---------------------------------------------------------
  @override
  void dispose() {
    // When this screen is destroyed, we MUST empty and destroy the "buckets" (controllers).
    // If we don't, the app will have a "memory leak" and slow down the phone over time.
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // 4. THE VISUAL DESIGN (The actual UI drawn on screen)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Applies your signature Deep Dark Green background
      // SafeArea ensures your app doesn't hide behind the phone's camera notch or battery icon
      body: SafeArea(
        child: Center(
          // SingleChildScrollView is crucial! It allows the screen to scroll up when the phone's keyboard pops up, preventing "Bottom Overflow" errors.
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0), // Adds breathing room on the left and right sides
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, // Centers everything vertically
                children: [

                  // ---------------------------------------------------
                  // 5. THE LOGO SECTION
                  // ---------------------------------------------------
                  Container(
                    width: 150,
                    height: 150,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, // Forces the container into a perfect circle
                        border: Border.all(color: Color(0xFFF4D03F), width: 3), // Adds a 3-pixel Gold border
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3), // Creates a soft, dark shadow behind the logo
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ]
                    ),
                    // ClipOval ensures the square image inside gets cleanly cut into the circle shape
                    child: ClipOval(
                      child: Image.asset(
                        'assets/smarttabung.png',
                        fit: BoxFit.cover, // Forces the image to zoom and fill the entire circle without stretching
                      ),
                    ),
                  ),

                  SizedBox(height: 30), // Empty invisible spacer

                  // ---------------------------------------------------
                  // 6. THE WELCOME TEXT
                  // ---------------------------------------------------
                  Text(
                    'SECURE ACCESS PORTAL',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF4D03F), // Gold text
                        letterSpacing: 1.5 // Spreads the letters out slightly for a modern look
                    ),
                  ),

                  SizedBox(height: 40),

                  // ---------------------------------------------------
                  // 7. THE EMAIL INPUT BOX
                  // ---------------------------------------------------
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white, // White background for the text field
                      borderRadius: BorderRadius.circular(10), // Smooth, rounded corners
                    ),
                    child: TextField(
                      controller: _emailController, // Links this box to our email "bucket"
                      keyboardType: TextInputType.emailAddress, // Tells the phone to show a keyboard with the '@' symbol ready
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Admin Email',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        prefixIcon: Icon(Icons.person, color: Color(0xFF0D4D3D)), // Adds a small person icon on the left
                        border: InputBorder.none, // Removes the ugly default underline
                        contentPadding: EdgeInsets.all(20), // Makes the box taller and more comfortable to tap
                      ),
                    ),
                  ),

                  SizedBox(height: 15),

                  // ---------------------------------------------------
                  // 8. THE PASSWORD INPUT BOX
                  // ---------------------------------------------------
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _passwordController, // Links this box to our password "bucket"
                      obscureText: true, // IMPORTANT: Turns the password characters into hidden dots (*****)
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Password',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        prefixIcon: Icon(Icons.lock, color: Color(0xFF0D4D3D)), // Adds a small padlock icon
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(20),
                      ),
                    ),
                  ),

                  SizedBox(height: 40),

                  // ---------------------------------------------------
                  // 9. THE LOGIN BUTTON
                  // ---------------------------------------------------
                  ElevatedButton(
                    onPressed: signIn, // When tapped, triggers the signIn() function we wrote at the top
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF117A65), // An Emerald green button color
                      minimumSize: Size(double.infinity, 55), // Stretches the button to full width and sets the height
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: Color(0xFFF4D03F), width: 1.5) // Adds a thin gold outline
                      ),
                    ),
                    child: Text(
                      'SIGN IN',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                  ),

                  SizedBox(height: 20),

                  // ---------------------------------------------------
                  // 10. THE REGISTER LINK
                  // ---------------------------------------------------
                  // A Row widget places items side-by-side horizontally
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "No access credentials? ",
                        style: TextStyle(color: Colors.white70),
                      ),
                      // GestureDetector makes the plain text act like a clickable button
                      GestureDetector(
                        onTap: () {
                          // Slides the user over to the Registration screen
                          Navigator.push(context, MaterialPageRoute(builder: (context) => RegisterPage()));
                        },
                        child: Text(
                          "REGISTER",
                          style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}