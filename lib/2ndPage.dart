// Brings in the main Firebase engine
import 'package:firebase_core/firebase_core.dart';
// Brings in the Realtime Database tool so we can read AND write data
import 'package:firebase_database/firebase_database.dart';
// Brings in the core Flutter UI tools (colors, switches, cards)
import 'package:flutter/material.dart';

// Uses a StatefulWidget because the switches will toggle back and forth (changing state)
class TabungControlPage extends StatefulWidget {
  @override
  State<TabungControlPage> createState() => _TabungControlPageState();
}

class _TabungControlPageState extends State<TabungControlPage> {
  // ---------------------------------------------------------
  // 1. THE DATABASE CONNECTION
  // ---------------------------------------------------------
  // Creates a direct link to your specific Firebase database URL
  final DatabaseReference _myRTDB = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: "https://smarttabungproject-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  // ---------------------------------------------------------
  // 2. LOCAL VARIABLES (The Switches' Memory)
  // ---------------------------------------------------------
  bool systemArmed = false; // Remembers if the master alarm is on/off
  bool led1Switch = false;  // Remembers if LED 1 is on/off
  bool led2Switch = false;  // Remembers if LED 2 is on/off

  // ---------------------------------------------------------
  // 3. READING FROM THE CLOUD (Listening for changes)
  // ---------------------------------------------------------
  // This ensures that if you press the physical button on the ESP32 box,
  // the app switches will automatically flip to match it!
  void readSwitchStatus() {

    // Listens to the Armed status in the database
    _myRTDB.child('TabungControl/systemArmed').onValue.listen((event) {
      // If the screen is open, update the variable and redraw the screen
      if(mounted) setState(() => systemArmed = (event.snapshot.value == true));
    });

    // Listens to the LED 1 status in the database
    _myRTDB.child('TabungControl/led1Status').onValue.listen((event) {
      if(mounted) setState(() => led1Switch = (event.snapshot.value == true));
    });

    // Listens to the LED 2 status in the database
    _myRTDB.child('TabungControl/led2Status').onValue.listen((event) {
      if(mounted) setState(() => led2Switch = (event.snapshot.value == true));
    });
  }

  // ---------------------------------------------------------
  // 4. WRITING TO THE CLOUD (Sending commands)
  // ---------------------------------------------------------

  // This triggers when you tap the Armed/Disarmed switch on your phone
  void updateSystemArmed(bool value) {
    // 1. Push the new True/False value up to Firebase
    _myRTDB.child('TabungControl/systemArmed').set(value);
    // 2. Update the app screen instantly so the switch animates smoothly
    setState(() => systemArmed = value);
  }

  // This triggers when you tap the LED 1 switch
  void updateLed1Status(bool value) {
    _myRTDB.child('TabungControl/led1Status').set(value);
    setState(() => led1Switch = value);
  }

  // This triggers when you tap the LED 2 switch
  void updateLed2Status(bool value) {
    _myRTDB.child('TabungControl/led2Status').set(value);
    setState(() => led2Switch = value);
  }

  // ---------------------------------------------------------
  // 5. APP LIFECYCLE
  // ---------------------------------------------------------
  @override
  void initState() {
    super.initState();
    // Start listening to the database the moment this page opens
    readSwitchStatus();
  }

  // ---------------------------------------------------------
  // 6. THE VISUAL DESIGN (UI)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Deep Dark Green background

      // Top Navigation Bar
      appBar: AppBar(
        title: Text('Control Panel', style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold)), // Gold title
        centerTitle: true,
        backgroundColor: Colors.transparent, // Blends into the background
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white), // White back arrow
      ),

      // Padding gives breathing room around the edges
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          children: [

            // ---------------------------------------------------
            // MASTER ALARM SWITCH
            // ---------------------------------------------------
            Text('Armed/Disarm Function', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            SizedBox(height: 10),

            Card(
              // DYNAMIC COLOR: If armed, turn the card dark red. If disarmed, keep it green.
              color: systemArmed ? Colors.red[900] : Color(0xFF117A65),
              elevation: 4,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                  // DYNAMIC BORDER: Red outline if armed, gold if disarmed
                  side: BorderSide(color: systemArmed ? Colors.redAccent : Color(0xFFF4D03F), width: 1.5)
              ),
              // ListTile is a great pre-built widget for making rows with text and icons
              child: ListTile(
                contentPadding: EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                leading: CircleAvatar(
                  backgroundColor: Colors.white24,
                  // DYNAMIC ICON: Show a locked padlock if armed, open padlock if disarmed
                  child: Icon(
                    systemArmed ? Icons.lock : Icons.lock_open,
                    color: Colors.white,
                  ),
                ),
                // DYNAMIC TEXT: Armed vs Disarmed
                title: Text(
                  systemArmed ? 'SYSTEM ARMED' : 'SYSTEM DISARMED',
                  style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white),
                ),
                // The actual toggle switch!
                trailing: Switch(
                  value: systemArmed, // Connects the switch to our local variable
                  activeColor: Colors.white,
                  activeTrackColor: Colors.redAccent, // The track turns red when on
                  inactiveThumbColor: Color(0xFFF4D03F), // The thumb is gold when off
                  inactiveTrackColor: Colors.black26,
                  // When the user taps it, run our 'write to cloud' function
                  onChanged: (bool value) => updateSystemArmed(value),
                ),
              ),
            ),

            SizedBox(height: 40),

            // ---------------------------------------------------
            // MANUAL LED SWITCHES
            // ---------------------------------------------------
            Text('Manual LED Control', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            SizedBox(height: 10),

            // LED 1 CARD
            Card(
              color: Color(0xFF117A65),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                // DYNAMIC ICON: If the LED is on, color the lightbulb gold. If off, color it dim white.
                leading: Icon(Icons.lightbulb, color: led1Switch ? Color(0xFFF4D03F) : Colors.white30, size: 30),
                title: Text('LED 1', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                trailing: Switch(
                  value: led1Switch,
                  activeColor: Color(0xFFF4D03F), // Gold when ON
                  inactiveTrackColor: Colors.black26,
                  onChanged: (bool value) => updateLed1Status(value), // Writes to database
                ),
              ),
            ),

            SizedBox(height: 10),

            // LED 2 CARD (Identical logic to LED 1)
            Card(
              color: Color(0xFF117A65),
              elevation: 2,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: ListTile(
                leading: Icon(Icons.lightbulb, color: led2Switch ? Color(0xFFF4D03F) : Colors.white30, size: 30),
                title: Text('LED 2', style: TextStyle(fontWeight: FontWeight.bold, color: Colors.white)),
                trailing: Switch(
                  value: led2Switch,
                  activeColor: Color(0xFFF4D03F),
                  inactiveTrackColor: Colors.black26,
                  onChanged: (bool value) => updateLed2Status(value),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}