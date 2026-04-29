// Brings in the core Flutter tools to draw the screen
import 'package:flutter/material.dart';
// Brings in the main Firebase engine
import 'package:firebase_core/firebase_core.dart';
// Brings in the Realtime Database tool to read our history logs
import 'package:firebase_database/firebase_database.dart';

// ---------------------------------------------------------
// 1. CUSTOM DATA BLUEPRINT
// ---------------------------------------------------------
// This creates a custom "Package" to hold two pieces of data together:
// The actual temperature number (e.g., 32.5) AND the exact time it was recorded (e.g., "14:30:05")
class TempRecord {
  double temperature;
  String timeLabel;
  TempRecord(this.temperature, this.timeLabel);
}

// Uses a StatefulWidget because the graph and the list will grow and change over time
class HistoryGraphPage extends StatefulWidget {
  @override
  State<HistoryGraphPage> createState() => _HistoryGraphPageState();
}

class _HistoryGraphPageState extends State<HistoryGraphPage> {
  // ---------------------------------------------------------
  // 2. DATABASE & LOCAL MEMORY
  // ---------------------------------------------------------
  // Connects directly to your Firebase database URL
  final DatabaseReference _myRTDB = FirebaseDatabase.instanceFor(
    app: Firebase.app(),
    databaseURL: "https://smarttabungproject-default-rtdb.asia-southeast1.firebasedatabase.app/",
  ).ref();

  // Creates an empty list that will hold our custom TempRecord packages
  List<TempRecord> tempHistory = [];
  // Creates an empty list to hold the text of our security warnings
  List<String> securityLog = [];
  // Holds today's date for the top of the graph
  String currentDate = "";

  // ---------------------------------------------------------
  // 3. CLOUD LISTENERS
  // ---------------------------------------------------------
  void listenToLiveHistory() {

    // A. The Graph Listener (Updates every 3 seconds when ESP32 pushes new temp)
    _myRTDB.child('TabungData/Temperature').onValue.listen((event) {
      if (mounted && event.snapshot.value != null) {
        // Converts the Firebase data into a decimal number (double)
        double newTemp = double.parse(event.snapshot.value.toString());
        // Grabs the exact current time from the phone
        DateTime now = DateTime.now();
        // Formats the time to look clean (e.g., "08:05:09") by adding a '0' if the number is single-digit
        String timeStr = "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";

        setState(() {
          currentDate = "${now.day}/${now.month}/${now.year}";
          // Adds the new temperature and time to our list
          tempHistory.add(TempRecord(newTemp, timeStr));
          // IMPORTANT: If the list gets longer than 6 items, remove the oldest one (index 0).
          // This keeps the graph moving forward without flying off the edge of the screen!
          if (tempHistory.length > 6) tempHistory.removeAt(0);
        });
      }
    });

    // B. The Intrusion Log Listener (Downloads the permanent history)
    _myRTDB.child('TabungHistory').onValue.listen((event) {
      if (mounted) {
        // Create a temporary blank list
        List<String> downloadedLogs = [];
        if (event.snapshot.value != null) {
          // Loop through every single item inside the "TabungHistory" folder in Firebase
          for (final child in event.snapshot.children) {
            // Add each warning message to our temporary list
            downloadedLogs.add(child.value.toString());
          }
        }
        setState(() {
          // Reverse the list so the newest/latest intrusions show up at the TOP of the screen, not the bottom
          securityLog = downloadedLogs.reversed.toList();
        });
      }
    });
  }

  // ---------------------------------------------------------
  // 4. DELETE HISTORY FUNCTION
  // ---------------------------------------------------------
  void clearHistory() {
    // This simple command completely wipes the 'TabungHistory' folder from Google's servers
    _myRTDB.child('TabungHistory').remove();
  }

  @override
  void initState() {
    super.initState();
    // Start listening the moment the page opens
    listenToLiveHistory();
  }

  // ---------------------------------------------------------
  // 5. VISUAL UI (Scaffold)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Deep green theme
      appBar: AppBar(
        title: Text('Live Analytics', style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Padding(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start, // Aligns text to the left
          children: [

            // Header for the Graph
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('TEMPERATURE TIMELINE', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                Text(currentDate, style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold)), // Shows today's date
              ],
            ),
            SizedBox(height: 10),

            // ---------------------------------------------------
            // THE CUSTOM GRAPH CONTAINER
            // ---------------------------------------------------
            Card(
              color: Color(0xFF117A65),
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              child: Container(
                height: 250, // Keeps the graph contained to 250 pixels tall
                width: double.infinity,
                padding: EdgeInsets.only(top: 30, bottom: 20, left: 15, right: 15),
                // CustomPaint acts like a blank canvas where we can draw lines and circles using math
                child: CustomPaint(
                  painter: LineGraphPainter(tempHistory), // We pass our temperature list to the painter
                ),
              ),
            ),

            SizedBox(height: 30),

            // ---------------------------------------------------
            // INTRUSION LOG HEADER & CLEAR BUTTON
            // ---------------------------------------------------
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('INTRUSION LOG', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
                // A small red button to delete the history
                ElevatedButton.icon(
                  onPressed: clearHistory, // Triggers our wipe function
                  icon: Icon(Icons.delete_forever, color: Colors.white, size: 18),
                  label: Text('CLEAR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[800],
                      minimumSize: Size(80, 35),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8))
                  ),
                )
              ],
            ),
            SizedBox(height: 10),

            // ---------------------------------------------------
            // THE SCROLLING LOG LIST
            // ---------------------------------------------------
            // Expanded forces this box to stretch down and fill all remaining screen space
            Expanded(
              child: Card(
                color: Color(0xFF117A65),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                // TERNARY OPERATOR: If the log is empty, show a grey shield icon.
                child: securityLog.isEmpty
                    ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.shield, color: Colors.white24, size: 40),
                        SizedBox(height: 10),
                        Text("No Intrusions Logged", style: TextStyle(color: Colors.white54, fontStyle: FontStyle.italic)),
                      ],
                    )
                )
                // If the log is NOT empty, build a scrolling list
                    : ListView.builder(
                  itemCount: securityLog.length, // How many items to draw
                  itemBuilder: (context, index) {
                    return ListTile(
                      leading: Icon(Icons.warning_amber_rounded, color: Colors.redAccent), // Red warning icon
                      title: Text(
                        securityLog[index], // Grabs the specific message from the list (e.g., "[14:30] MOTION DETECTED")
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.redAccent),
                      ),
                      // Adds a subtle black line between list items
                      shape: Border(bottom: BorderSide(color: Colors.black12)),
                    );
                  },
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------
// CUSTOM LINE GRAPH PAINTER (The Math Behind the Drawing)
// ---------------------------------------------------------
class LineGraphPainter extends CustomPainter {
  List<TempRecord> data;
  LineGraphPainter(this.data);

  // This function is like handing Flutter a paintbrush and telling it exactly where to move
  @override
  void paint(Canvas canvas, Size size) {
    // If we have no data yet, don't draw anything
    if (data.isEmpty) return;

    // Creates the "Brush" for the Gold line
    Paint linePaint = Paint()
      ..color = Color(0xFFF4D03F)
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;

    // Creates the "Brush" for the White dots on the graph
    Paint pointPaint = Paint()
      ..color = Colors.white
      ..style = PaintingStyle.fill;

    Path path = Path(); // A 'Path' is a series of connected lines

    // We set our graph's minimum scale to 20°C and max to 45°C
    double minTemp = 20.0;
    double maxTemp = 45.0;
    double tempRange = maxTemp - minTemp;

    // Calculates how far apart the dots should be spaced horizontally (X-axis)
    double widthStep = size.width / (data.length > 1 ? data.length - 1 : 1);

    // Loops through every temperature point we have
    for (int i = 0; i < data.length; i++) {
      double x = i * widthStep; // Calculates the Left-to-Right position

      // Math to figure out how high up the dot should go based on our 20-45 scale
      double normalizedY = (data[i].temperature - minTemp) / tempRange;
      if (normalizedY < 0) normalizedY = 0; // Prevents the dot from dropping below the box
      if (normalizedY > 1) normalizedY = 1; // Prevents the dot from shooting through the roof

      // Calculates the Up-and-Down position (Y-axis)
      double y = size.height - (normalizedY * size.height) - 30;

      // If it's the very first dot, move our pen there.
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        // For every dot after the first, draw a line connecting them
        path.lineTo(x, y);
      }

      // Draw a solid white circle at this exact coordinate
      canvas.drawCircle(Offset(x, y), 6, pointPaint);

      // --- Draw the Temperature Text above the dot ---
      TextPainter tempPainter = TextPainter(
        text: TextSpan(text: '${data[i].temperature}°', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12)),
        textDirection: TextDirection.ltr,
      );
      tempPainter.layout();
      // Paints the text slightly to the left and 20 pixels ABOVE the dot
      tempPainter.paint(canvas, Offset(x - (tempPainter.width / 2), y - 20));

      // --- Draw the Time Text below the graph ---
      TextPainter timePainter = TextPainter(
        text: TextSpan(text: data[i].timeLabel, style: TextStyle(color: Colors.white54, fontSize: 10)),
        textDirection: TextDirection.ltr,
      );
      timePainter.layout();
      // Paints the text at the very bottom of the screen
      timePainter.paint(canvas, Offset(x - (timePainter.width / 2), size.height - 10));
    }

    // --- Draw the Semi-Transparent Gold Gradient under the line ---
    if (data.length > 1) {
      Path fillPath = Path.from(path); // Copies our jagged line
      fillPath.lineTo(size.width, size.height - 30); // Draws straight down to the bottom right
      fillPath.lineTo(0, size.height - 30); // Draws straight across to the bottom left
      fillPath.close(); // Connects back to the first dot to create a solid filled shape

      // Creates a shader brush that fades from Gold at the top to transparent at the bottom
      Paint fillPaint = Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFF4D03F).withOpacity(0.3), Colors.transparent],
        ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));

      // Fills the shape with the gradient
      canvas.drawPath(fillPath, fillPaint);
    }

    // Finally, draw the sharp Gold line on top of the gradient
    canvas.drawPath(path, linePaint);
  }

  // Tells Flutter that if data changes, it needs to wipe the canvas and repaint it immediately
  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return true;
  }
}