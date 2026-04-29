// Brings in the core Flutter tools to build the screen (colors, buttons, cards)
import 'package:flutter/material.dart';
// Brings in the main Firebase engine
import 'package:firebase_core/firebase_core.dart';
// Brings in the Realtime Database tool so the app can read the ESP32 sensor data
import 'package:firebase_database/firebase_database.dart';
// Brings in the Authentication tool so we can safely log the user out
import 'package:firebase_auth/firebase_auth.dart';

// Links to all the other pages in your app so the buttons know where to go
import '2ndPage.dart'; // Alarm Controls
import '3rdPage.dart'; // Live Analytics (History Graph)
import '4thPage.dart'; // Academic Integrity
import '5thPage.dart'; // Masjid Media
import 'login.dart';   // Login Page (for logging out)

// Brings in the Google Fonts package for the professional Montserrat and Lato typography
import 'package:google_fonts/google_fonts.dart';

// Uses a StatefulWidget because the numbers and colors on this screen will change
// constantly as the hardware sensors detect new things.
class SmartTabungHome extends StatefulWidget {
  @override
  State<SmartTabungHome> createState() => _SmartTabungHomeState();
}

class _SmartTabungHomeState extends State<SmartTabungHome> {
  // ---------------------------------------------------------
  // 1. THE DATABASE CONNECTION
  // ---------------------------------------------------------
  // Creates a direct, live pipeline (_myRTDB) to your specific Firebase cloud database.
  final DatabaseReference _myRTDB = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: "https://smarttabungproject-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  // ---------------------------------------------------------
  // 2. THE LOCAL MEMORY (Variables)
  // ---------------------------------------------------------
  // These hold the data temporarily on the phone so the screen can display it.
  bool systemArmed = false;     // True = Armed, False = Disarmed
  String liveTemp = "--";       // Holds temperature (starts as "--" until data arrives)
  String liveHum = "--";        // Holds humidity
  bool motionDetected = false;  // True if IR sensor tripped
  bool vibrationDetected = false; // True if Vibration sensor tripped

  // ---------------------------------------------------------
  // 3. THE REAL-TIME LISTENERS (The Magic of IoT)
  // ---------------------------------------------------------
  void readLiveStatus() {
    // .onValue.listen means the app is CONSTANTLY listening to this database path.
    // The exact millisecond the ESP32 changes the data, the app pulls it down.

    // Listens to the Armed/Disarmed status
    _myRTDB.child('TabungControl/systemArmed').onValue.listen((event) {
      if (mounted) { // mounted checks if the screen is still open to prevent crashes
        setState(() { // setState forces the screen to instantly redraw with the new data
          systemArmed = (event.snapshot.value == true);
        });
      }
    });

    // Listens to the DHT11 Temperature sensor
    _myRTDB.child('TabungData/Temperature').onValue.listen((event) {
      if (mounted) {
        setState(() {
          // Grabs the value, turns it into text, or keeps "--" if it fails
          liveTemp = event.snapshot.value?.toString() ?? "--";
        });
      }
    });

    // Listens to the DHT11 Humidity sensor
    _myRTDB.child('TabungData/Humidity').onValue.listen((event) {
      if (mounted) {
        setState(() {
          liveHum = event.snapshot.value?.toString() ?? "--";
        });
      }
    });

    // Listens to the IR Motion sensor (Intrusion logic)
    _myRTDB.child('TabungData/Motion').onValue.listen((event) {
      if (mounted) {
        setState(() {
          motionDetected = (event.snapshot.value == true);
        });
      }
    });

    // Listens to the Vibration sensor (Intrusion logic)
    _myRTDB.child('TabungData/Vibration').onValue.listen((event) {
      if (mounted) {
        setState(() {
          vibrationDetected = (event.snapshot.value == true);
        });
      }
    });
  }

  // ---------------------------------------------------------
  // 4. APP LIFECYCLE
  // ---------------------------------------------------------
  @override
  void initState() {
    super.initState();
    // The moment this page opens, start the real-time listeners from step 3!
    readLiveStatus();
  }

  // ---------------------------------------------------------
  // 5. THE VISUAL DASHBOARD (What the user sees)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Deep Dark Green Theme

      // THE TOP NAVIGATION BAR
      appBar: AppBar(
        backgroundColor: Color(0xFF117A65), // Slightly lighter green
        elevation: 0, // Removes the drop shadow
        title: Text(
            'Smart Tabung',
            style: GoogleFonts.montserrat(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold, letterSpacing: 1.2)
        ),
        centerTitle: true,
        actions: [
          // THE LOGOUT BUTTON
          IconButton(
            icon: Icon(Icons.logout, color: Color(0xFFF4D03F)), // Gold logout icon
            onPressed: () async {
              // Securely signs the user out of the Firebase session
              await FirebaseAuth.instance.signOut();
              // Destroys the dashboard and kicks them back to the Login screen
              Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => LoginPage()));
            },
          )
        ],
      ),

      // SingleChildScrollView allows the dashboard to scroll if the phone screen is small
      body: SingleChildScrollView(
        child: Column(
          children: [

            // ---------------------------------------------------
            // CARD 1: THE HEADER IMAGE
            // ---------------------------------------------------
            Container(
              width: double.infinity, // Stretches all the way across the screen
              height: 200, // 200 pixels tall
              decoration: BoxDecoration(
                color: Color(0xFF117A65),
                // Rounds ONLY the bottom two corners for a sleek design
                borderRadius: BorderRadius.only(
                  bottomLeft: Radius.circular(30),
                  bottomRight: Radius.circular(30),
                ),
                // Pulls a placeholder image from the web
                image: DecorationImage(
                  image: NetworkImage('https://4.bp.blogspot.com/-LxAULCIQ_r0/U2XEgyo8bUI/AAAAAAAAASE/BaZWDrhLQGQ/s1600/453-Masjid+Negeri+Sabah.JPG'),
                  fit: BoxFit.cover, // Ensures the image fills the space
                  // Darkens the image slightly so the white text on top is easy to read
                  colorFilter: ColorFilter.mode(Colors.black.withOpacity(0.3), BlendMode.darken),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Text(
                    'Welcome to Masjid Security System',
                    textAlign: TextAlign.center,
                    style: GoogleFonts.montserrat(fontSize: 24, fontWeight: FontWeight.bold, color: Colors.white, letterSpacing: 1.2),
                  ),
                ),
              ),
            ),

            SizedBox(height: 30),

            // ---------------------------------------------------
            // CARD 2: SYSTEM STATUS (Armed/Disarmed)
            // ---------------------------------------------------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                color: Color(0xFF117A65),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15),
                    side: BorderSide(color: Color(0xFFF4D03F).withOpacity(0.5), width: 1) // Faded gold border
                ),
                elevation: 4, // Gives the card a 3D shadow effect
                child: Padding(
                  padding: EdgeInsets.all(25.0),
                  child: Column(
                    children: [
                      Text('SYSTEM STATUS', style: GoogleFonts.montserrat(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.bold)),
                      SizedBox(height: 10),
                      // TERNARY OPERATOR (? :) : If systemArmed is true, show '🔒 ARMED' in Red. If false, show '🔓 DISARMED' in Gold.
                      Text(
                          systemArmed ? '🔒 ARMED' : '🔓 DISARMED',
                          style: GoogleFonts.montserrat(
                            fontSize: 32,
                            fontWeight: FontWeight.bold,
                            color: systemArmed ? Colors.redAccent : Color(0xFFF4D03F),
                          )
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 15),

            // ---------------------------------------------------
            // CARD 3: LIVE SENSOR ARRAY (Intrusion Detection)
            // ---------------------------------------------------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                color: Color(0xFF117A65),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text('LIVE SENSORS', style: GoogleFonts.montserrat(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.bold)),
                      SizedBox(height: 15),
                      // Row places the two sensors side-by-side
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Left side: PIR/IR Motion Sensor
                          Column(
                            children: [
                              Icon(Icons.directions_run, color: motionDetected ? Colors.redAccent : Colors.white70, size: 30),
                              SizedBox(height: 8),
                              Text('PIR/Motion', style: GoogleFonts.lato(color: Colors.white, fontSize: 14)),
                              Text(motionDetected ? 'DETECTED' : 'CLEAR', style: GoogleFonts.montserrat(color: motionDetected ? Colors.redAccent : Color(0xFFF4D03F), fontWeight: FontWeight.bold)),
                            ],
                          ),
                          // The thin vertical dividing line between the sensors
                          Container(height: 50, width: 1, color: Colors.white24),
                          // Right side: Vibration Sensor
                          Column(
                            children: [
                              Icon(Icons.vibration, color: vibrationDetected ? Colors.redAccent : Colors.white70, size: 30),
                              SizedBox(height: 8),
                              Text('Vibration', style: GoogleFonts.lato(color: Colors.white, fontSize: 14)),
                              Text(vibrationDetected ? 'DETECTED' : 'CLEAR', style: GoogleFonts.montserrat(color: vibrationDetected ? Colors.redAccent : Color(0xFFF4D03F), fontWeight: FontWeight.bold)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 15),

            // ---------------------------------------------------
            // CARD 4: ENVIRONMENT SENSOR (DHT11)
            // ---------------------------------------------------
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: Card(
                color: Color(0xFF117A65),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                elevation: 4,
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Text('ENVIRONMENT', style: GoogleFonts.montserrat(fontSize: 14, color: Colors.white70, fontWeight: FontWeight.bold)),
                      SizedBox(height: 15),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                        children: [
                          // Left side: Temperature using custom flaticon asset
                          Column(
                            children: [
                              Image.asset('assets/thermometer.png', width: 45, height: 45),
                              SizedBox(height: 8),
                              // Injects the liveTemp variable directly into the string with the °C symbol
                              Text('$liveTemp°C', style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                            ],
                          ),
                          Container(height: 50, width: 1, color: Colors.white24),
                          // Right side: Humidity using custom flaticon asset
                          Column(
                            children: [
                              Image.asset('assets/humidity.png', width: 45, height: 45),
                              SizedBox(height: 8),
                              // Injects the liveHum variable
                              Text('$liveHum%', style: GoogleFonts.montserrat(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),

            SizedBox(height: 40),

            // ---------------------------------------------------
            // 5. THE MAIN MENU NAVIGATION BUTTONS
            // ---------------------------------------------------

            // Button 1: Takes user to the hardware control switches (2ndPage)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  // Navigator.push slides the new screen over the current one
                  Navigator.push(context, MaterialPageRoute(builder: (context) => TabungControlPage()));
                },
                icon: Image.asset('assets/siren.png', width: 24, height: 24),
                label: Text('ALARM CONTROLS', style: GoogleFonts.montserrat(color: Color(0xFF0D4D3D), fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFFF4D03F), // Solid gold button
                    minimumSize: Size(double.infinity, 55),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
              ),
            ),

            SizedBox(height: 15),

            // Button 2: Takes user to the Firebase History Logs (3rdPage)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => HistoryGraphPage()));
                },
                icon: Icon(Icons.analytics, color: Colors.white),
                label: Text('LIVE ANALYTICS', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent, // Outline button style
                    minimumSize: Size(double.infinity, 55),
                    side: BorderSide(color: Color(0xFFF4D03F), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
              ),
            ),

            SizedBox(height: 15),

            // Button 3: Takes user to your Project Declaration page (4thPage)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => AcademicIntegrity()));
                },
                icon: Icon(Icons.school, color: Colors.white),
                label: Text('ACADEMIC INTEGRITY', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    minimumSize: Size(double.infinity, 55),
                    side: BorderSide(color: Color(0xFFF4D03F), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
              ),
            ),

            SizedBox(height: 15),

            // Button 4: Takes user to the embedded YouTube Player (5thPage)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 20),
              child: ElevatedButton.icon(
                onPressed: () {
                  Navigator.push(context, MaterialPageRoute(builder: (context) => MasjidMediaPage()));
                },
                icon: Icon(Icons.play_circle_fill, color: Colors.white),
                label: Text('MASJID MEDIA', style: GoogleFonts.montserrat(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.transparent,
                    minimumSize: Size(double.infinity, 55),
                    side: BorderSide(color: Color(0xFFF4D03F), width: 1.5),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10))
                ),
              ),
            ),

            SizedBox(height: 40), // Extra space at bottom to scroll easily
          ],
        ),
      ),
    );
  }
}