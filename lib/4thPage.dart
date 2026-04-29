// Brings in the core Flutter tools to build the visual screen
import 'package:flutter/material.dart';
// Brings in the Google Fonts package to use custom, professional typography
import 'package:google_fonts/google_fonts.dart';

// Uses a StatefulWidget to keep the page structure consistent with the rest of your app
class AcademicIntegrity extends StatefulWidget {
  @override
  State<AcademicIntegrity> createState() => _AcademicIntegrityState();
}

class _AcademicIntegrityState extends State<AcademicIntegrity> {

  // ---------------------------------------------------------
  // 1. THE VISUAL ROOT (Scaffold)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    // Scaffold provides the basic blank page structure for the screen
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Your signature Deep Dark Green background

      // ---------------------------------------------------
      // 2. TOP NAVIGATION BAR
      // ---------------------------------------------------
      appBar: AppBar(
        backgroundColor: Colors.transparent, // Makes the top bar blend into the background
        title: Text(
            'Academic Integrity',
            // Uses Montserrat font, makes it Gold and Bold
            style: GoogleFonts.montserrat(
                color: Color(0xFFF4D03F),
                fontWeight: FontWeight.bold
            )
        ),
        centerTitle: true, // Centers the title text perfectly
        elevation: 0, // Removes the drop shadow below the app bar
        iconTheme: IconThemeData(color: Colors.white), // Ensures the back arrow is white
      ),

      // ---------------------------------------------------
      // 3. RESPONSIVE WEB DESIGN (Center & ConstrainedBox)
      // ---------------------------------------------------
      // We wrap the entire body in a Center widget
      body: Center(
        // ConstrainedBox forces the content to never stretch wider than 800 pixels.
        // This stops the text from looking stretched and ugly if the lecturer views it on a wide PC monitor!
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: 800),

          // Allows the user to scroll up and down if the screen is small
          child: SingleChildScrollView(
            // Adds 20 pixels of empty space around the edges
            child: Padding(
              padding: EdgeInsets.all(20.0),
              // Column stacks all of your widgets vertically from top to bottom
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center, // Centers items vertically
                crossAxisAlignment: CrossAxisAlignment.center, // Centers items horizontally
                children: [

                  SizedBox(height: 10), // Invisible spacer

                  // ---------------------------------------------------
                  // 4. THE GRADUATION GIF
                  // ---------------------------------------------------
                  Container(
                    width: 120, height: 120, // Forces the container to be a square
                    decoration: BoxDecoration(
                      shape: BoxShape.circle, // Rounds the square into a perfect circle
                      border: Border.all(color: Color(0xFFF4D03F), width: 2), // 2-pixel gold border
                      color: Colors.white, // Puts a white background behind the GIF so it pops
                    ),
                    // clipBehavior ensures the square GIF doesn't bleed outside the circular border
                    clipBehavior: Clip.antiAlias,
                    child: Padding(
                      padding: EdgeInsets.all(15.0), // Shrinks the GIF slightly inside the circle
                      // Loads your custom graduation cap animation!
                      child: Image.asset('assets/graduate.gif', fit: BoxFit.contain),
                    ),
                  ),

                  SizedBox(height: 30),

                  // ---------------------------------------------------
                  // 5. DECLARATION HEADER
                  // ---------------------------------------------------
                  Text(
                      'STUDENT DECLARATION',
                      style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2 // Spreads the letters apart slightly
                      )
                  ),

                  SizedBox(height: 15),

                  // ---------------------------------------------------
                  // 6. DECLARATION CARD
                  // ---------------------------------------------------
                  Card(
                    color: Color(0xFF117A65), // Emerald green card background
                    elevation: 4, // 3D drop shadow effect
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)), // Rounded corners
                    child: Padding(
                      padding: EdgeInsets.all(25.0), // Spacing inside the card
                      child: Text(
                        // \n\n creates line breaks (Enter key) between the numbered points
                        '1. This assessment is my sole effort.\n\n'
                            '2. Proper citation of references and borrowed intellectual property are acknowledged.\n\n'
                            '3. I have not practiced any copyright infringement.',
                        textAlign: TextAlign.left, // Aligns the text cleanly to the left
                        // Lato font is used here because it is highly readable for long paragraphs
                        style: GoogleFonts.lato(
                            fontSize: 16,
                            color: Colors.white,
                            height: 1.5 // Adds breathing room between the lines of text
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 40),

                  // ---------------------------------------------------
                  // 7. REFERENCES HEADER
                  // ---------------------------------------------------
                  Text(
                      'PROJECT REFERENCES',
                      style: GoogleFonts.montserrat(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                          letterSpacing: 1.2
                      )
                  ),

                  SizedBox(height: 15),

                  // ---------------------------------------------------
                  // 8. REFERENCES CARD
                  // ---------------------------------------------------
                  Card(
                    color: Color(0xFF117A65),
                    elevation: 4,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                        // Adds a very faint, semi-transparent gold border around this specific card
                        side: BorderSide(color: Color(0xFFF4D03F).withOpacity(0.3), width: 1)
                    ),
                    child: Padding(
                      padding: EdgeInsets.all(25.0),
                      child: Text(
                        // Your detailed list giving credit to your assets and AI support
                        'In accordance with academic honesty, the following external resources were utilized in this project:\n\n'
                            '• UI Icons: Vector assets (Siren, Thermometer, Humidity) sourced from Flaticon (flaticon.com).\n\n'
                            '• Picture/Video: Educational video of Masjid Negeri Sabah sourced from YouTube and Blogspot.\n\n'
                            '• Graphic Network Assets: Background imagery and visual components sourced from public domain web images (Blogspot).\n\n'
                            '• Development Support: Application logic, code structuring, and UI/UX design assistance guided by Google Gemini AI.',
                        textAlign: TextAlign.left,
                        style: GoogleFonts.lato(
                            fontSize: 15,
                            color: Colors.white70, // Slightly dimmer text (white70) to show it is a footnote
                            height: 1.6
                        ),
                      ),
                    ),
                  ),

                  SizedBox(height: 40), // Bottom padding
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}