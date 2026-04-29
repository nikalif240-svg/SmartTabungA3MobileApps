// Brings in the core Flutter tools to draw the screen
import 'package:flutter/material.dart';
// Brings in the specialized package that allows Flutter to stream YouTube videos
import 'package:youtube_player_flutter/youtube_player_flutter.dart';

// Uses a StatefulWidget because the video player changes states (playing, paused, buffering)
class MasjidMediaPage extends StatefulWidget {
  @override
  State<MasjidMediaPage> createState() => _MasjidMediaPageState();
}

class _MasjidMediaPageState extends State<MasjidMediaPage> {
  // ---------------------------------------------------------
  // 1. THE REMOTE CONTROL
  // ---------------------------------------------------------
  // The 'late' keyword means: "I promise I will set this up before the app tries to use it."
  // This controller acts as the remote control for the YouTube video.
  late YoutubePlayerController _controller;

  // ---------------------------------------------------------
  // 2. INITIALIZING THE VIDEO
  // ---------------------------------------------------------
  @override
  void initState() {
    super.initState();

    // We set up the remote control the moment the page opens
    _controller = YoutubePlayerController(
      // This is the specific 11-character ID from the end of the YouTube link for Masjid Negeri Sabah
      initialVideoId: 'GSg3h96uuwA',
      flags: YoutubePlayerFlags(
        autoPlay: false, // Prevents the video from blasting audio the second you open the page
        mute: false,     // Keeps the audio turned on
        enableCaption: true, // Turns on subtitles if the video has them
      ),
    );
  }

  // ---------------------------------------------------------
  // 3. MEMORY MANAGEMENT
  // ---------------------------------------------------------
  @override
  void dispose() {
    // CRITICAL: When the user leaves this page, we MUST destroy the video player.
    // If we don't, the video audio might keep playing invisibly in the background!
    _controller.dispose();
    super.dispose();
  }

  // ---------------------------------------------------------
  // 4. THE VISUAL DESIGN (UI)
  // ---------------------------------------------------------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFF0D4D3D), // Matches your signature Deep Dark Green Theme

      // Top Navigation Bar
      appBar: AppBar(
        title: Text('Masjid Media', style: TextStyle(color: Color(0xFFF4D03F), fontWeight: FontWeight.bold)),
        centerTitle: true,
        backgroundColor: Colors.transparent, // Blends smoothly into the background
        elevation: 0,
        iconTheme: IconThemeData(color: Colors.white), // White back arrow
      ),

      // SingleChildScrollView ensures the page can scroll if the video and announcements take up too much room
      body: SingleChildScrollView(
        child: Padding(
          padding: EdgeInsets.all(20.0), // Adds a 20px border around the edges
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start, // Aligns text to the left
            children: [

              Text('COMMUNITY VIDEO', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              SizedBox(height: 15),

              // ---------------------------------------------------
              // 5. THE YOUTUBE VIDEO CARD
              // ---------------------------------------------------
              Card(
                color: Color(0xFF117A65), // Emerald green background behind the video text
                elevation: 6, // Heavy drop shadow to make it pop
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(15), // Rounds the corners of the card
                    side: BorderSide(color: Color(0xFFF4D03F), width: 1.5) // Thin gold border
                ),
                // clipBehavior forces the square YouTube video to respect the rounded corners of our Card!
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    // The actual video player widget
                    YoutubePlayer(
                      controller: _controller, // Hands the "remote control" to the player
                      showVideoProgressIndicator: true, // Shows the red/gold loading bar at the bottom
                      progressIndicatorColor: Color(0xFFF4D03F), // Turns the loading circle Gold
                      progressColors: ProgressBarColors(
                        playedColor: Color(0xFFF4D03F), // Turns the timeline Gold instead of standard YouTube Red
                        handleColor: Colors.white, // The little drag circle is white
                      ),
                    ),

                    // The Text below the video
                    Padding(
                      padding: EdgeInsets.all(15.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                              'Masjid Negeri Sabah',
                              style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)
                          ),
                          SizedBox(height: 5), // Tiny gap
                          Text(
                              'Explore the beautiful architecture of Masjid Negeri Sabah!',
                              style: TextStyle(color: Colors.white70, fontSize: 14)
                          ),
                        ],
                      ),
                    )
                  ],
                ),
              ),

              SizedBox(height: 30),

              // ---------------------------------------------------
              // 6. ANNOUNCEMENTS SECTION
              // ---------------------------------------------------
              // This makes the page look like a real, professional community app rather than just a blank page with a video
              Text('ANNOUNCEMENTS', style: TextStyle(color: Colors.white70, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
              SizedBox(height: 15),

              // Announcement 1
              Card(
                color: Color(0xFF117A65),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile( // ListTile automatically formats an icon, title, and subtitle perfectly
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFF0D4D3D), // Dark circle behind the icon
                    child: Icon(Icons.campaign, color: Color(0xFFF4D03F)), // Gold megaphone icon
                  ),
                  title: Text('Gotong-Royong Weekend', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('Join us this Sunday morning for cleaning the compound.', style: TextStyle(color: Colors.white70)),
                ),
              ),

              SizedBox(height: 10),

              // Announcement 2
              Card(
                color: Color(0xFF117A65),
                elevation: 4,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: Color(0xFF0D4D3D),
                    child: Icon(Icons.menu_book, color: Color(0xFFF4D03F)), // Gold book icon
                  ),
                  title: Text('Kuliah Maghrib', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold)),
                  subtitle: Text('Tafsir Al-Quran session by Ustaz Ahmad Irsyad tonight at 10pm.', style: TextStyle(color: Colors.white70)),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}