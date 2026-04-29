// Brings in the core Flutter tools to draw the screen (colors, buttons, text fields)
import 'package:flutter/material.dart';
// Brings in the Firebase Authentication tool to securely create new user accounts
import 'package:firebase_auth/firebase_auth.dart';
// Links back to the Login page so the user can return if they already have an account
import 'login.dart';
// Links to your Main Dashboard (1stPage.dart) so we can send the user there after a successful registration
import '1stPage.dart';

// Uses a StatefulWidget because the screen updates dynamically (e.g., showing a loading circle)
class RegisterPage extends StatefulWidget {
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  // Controllers act as "buckets" to hold the text the user types into the text boxes.
  // We need THREE buckets here: one for email, one for password, and a new one to confirm the password.
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  // ---------------------------------------------------------
  // 1. THE REGISTRATION LOGIC (Talking to Firebase)
  // ---------------------------------------------------------
  void signUp() async {
    // Step A: Security Check! First, make sure the two passwords they typed actually match.
    // .trim() removes any accidental spaces the user might have typed at the end.
    if (_passwordController.text.trim() != _confirmPasswordController.text.trim()) {
      // If they don't match, show an error and STOP the function using 'return'
      showErrorMessage("Passwords do not match");
      return;
    }

    // Step B: Show a loading circle so the user knows the app is sending data to Google
    showDialog(
        context: context,
        builder: (context) {
          return Center(child: CircularProgressIndicator(color: Color(0xFFF4D03F))); // Gold loading spinner
        });

    // Step C: TRY to create a brand new account in Firebase
    try {
      // Notice this is 'createUserWithEmailAndPassword' (not signIn). It tells Firebase to make a new record.
      await FirebaseAuth.instance.createUserWithEmailAndPassword(
        email: _emailController.text.trim(),
        password: _passwordController.text.trim(),
      );

      // Step D: If the account is successfully created...
      Navigator.pop(context); // 1. Close the loading circle
      // 2. Destroy the registration page and securely move the user straight into the Dashboard
      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => SmartTabungHome()));

    } on FirebaseAuthException catch (e) {
      // Step E: If registration FAILS (e.g., password is too weak, email is already used)...
      Navigator.pop(context); // 1. Close the loading circle
      // 2. Trigger our custom error pop-up and show the exact error from Firebase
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
          backgroundColor: Colors.white, // Clean white background
          title: Text('Registration Error', style: TextStyle(color: Color(0xFF0D4D3D), fontWeight: FontWeight.bold)),
          content: Text(message, style: TextStyle(color: Colors.black87)), // The specific error message
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(context), // Closes the box when they click "OK"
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
    // When the user leaves this screen, we must empty and destroy all three "buckets".
    // This prevents memory leaks and keeps the app running fast.
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // 4. THE VISUAL DESIGN (The UI)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Deep Dark Green background
      // AppBar with a transparent background just to provide a clean "Back" arrow button at the top
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0, // Removes the drop shadow from the app bar
        iconTheme: IconThemeData(color: Colors.white), // Makes the back arrow white
      ),
      // SafeArea keeps UI away from the phone's camera notch
      body: SafeArea(
        child: Center(
          // SingleChildScrollView lets the screen scroll up when the keyboard appears
          child: SingleChildScrollView(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 30.0), // Adds side margins
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, // Centers content vertically
                children: [

                  // ---------------------------------------------------
                  // 5. THE LOGO SECTION
                  // ---------------------------------------------------
                  Container(
                    // Slightly smaller (120x120) than the login page to make room for the extra password box
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                        shape: BoxShape.circle, // Perfect circle
                        border: Border.all(color: Color(0xFFF4D03F), width: 3), // Gold border
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.3), // Soft drop shadow
                            blurRadius: 10,
                            spreadRadius: 2,
                          )
                        ]
                    ),
                    child: ClipOval(
                      child: Image.asset(
                        'assets/smarttabung.png',
                        fit: BoxFit.cover, // Fills the circle perfectly
                      ),
                    ),
                  ),

                  SizedBox(height: 20),

                  // ---------------------------------------------------
                  // 6. THE HEADER TEXT
                  // ---------------------------------------------------
                  Text(
                    'ADMIN REGISTRATION',
                    style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFFF4D03F), // Gold text
                        letterSpacing: 1.5 // Adds spacing between letters
                    ),
                  ),

                  SizedBox(height: 30),

                  // ---------------------------------------------------
                  // 7. THE EMAIL INPUT BOX
                  // ---------------------------------------------------
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10), // Rounded corners
                    ),
                    child: TextField(
                      controller: _emailController, // Links to our email bucket
                      keyboardType: TextInputType.emailAddress, // Shows email keyboard (with '@')
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'New Admin Email',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        prefixIcon: Icon(Icons.email, color: Color(0xFF0D4D3D)), // Small email icon
                        border: InputBorder.none, // Removes default underline
                        contentPadding: EdgeInsets.all(20),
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
                      controller: _passwordController, // Links to our password bucket
                      obscureText: true, // Hides the typing with dots (*****)
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Strong Password',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        prefixIcon: Icon(Icons.lock, color: Color(0xFF0D4D3D)), // Padlock icon
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(20),
                      ),
                    ),
                  ),

                  SizedBox(height: 15),

                  // ---------------------------------------------------
                  // 9. THE CONFIRM PASSWORD INPUT BOX
                  // ---------------------------------------------------
                  Container(
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: TextField(
                      controller: _confirmPasswordController, // Links to our confirm password bucket
                      obscureText: true, // Hides the typing with dots
                      style: TextStyle(color: Colors.black87),
                      decoration: InputDecoration(
                        hintText: 'Confirm Password',
                        hintStyle: TextStyle(color: Colors.grey[500]),
                        prefixIcon: Icon(Icons.lock_clock, color: Color(0xFF0D4D3D)), // Slightly different padlock icon
                        border: InputBorder.none,
                        contentPadding: EdgeInsets.all(20),
                      ),
                    ),
                  ),

                  SizedBox(height: 40),

                  // ---------------------------------------------------
                  // 10. THE REGISTER BUTTON
                  // ---------------------------------------------------
                  ElevatedButton(
                    onPressed: signUp, // Triggers the signUp() function at the top
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Color(0xFF117A65), // Emerald green
                      minimumSize: Size(double.infinity, 55), // Full width, 55px tall
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                          side: BorderSide(color: Color(0xFFF4D03F), width: 1.5) // Gold outline
                      ),
                    ),
                    child: Text(
                      'REGISTER',
                      style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold, letterSpacing: 1.2),
                    ),
                  ),

                  SizedBox(height: 20),

                  // ---------------------------------------------------
                  // 11. BACK TO LOGIN LINK
                  // ---------------------------------------------------
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        "Already an admin? ",
                        style: TextStyle(color: Colors.white70),
                      ),
                      // GestureDetector turns text into a clickable button
                      GestureDetector(
                        onTap: () {
                          // Slides the user back to the Login Page
                          Navigator.push(context, MaterialPageRoute(builder: (context) => LoginPage()));
                        },
                        child: Text(
                          "SIGN IN",
                          style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 20), // Extra padding at the bottom for scroll comfort
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}