import 'package:flutter/material.dart';
import 'dart:async';
import 'package:google_fonts/google_fonts.dart';
import 'package:video_player/video_player.dart';

class EyeExercisePage extends StatelessWidget {
  const EyeExercisePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      appBar: AppBar(
        title: const Text("Eye Exercises"),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            exerciseCard(context, "20-20-20 Rule",
                "assets/images/202020.gif", true),

            exerciseCard(context, "Palm Relaxation",
                "assets/images/palm.gif", false),

            exerciseCard(context, "Blinking Exercise",
                "assets/images/blink.gif", false),

            exerciseCard(context, "Eye Movement",
                "assets/images/move.gif", false),

            exerciseCard(context, "Focus Zooming",
                "assets/images/zoom.mp4", false),

            exerciseCard(context, "Thumb Exercise",
                "assets/images/thumb.mp4", false),
          ],
        ),
      ),
    );
  }

  Widget exerciseCard(
      BuildContext context,
      String title,
      String gif,
      bool hasTimer,
      ) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ExerciseDetailPage(
              title: title,
              gifPath: gif,
              hasTimer: hasTimer,
            ),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 16),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white.withOpacity(0.08),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            const Icon(Icons.remove_red_eye,
                color: Colors.white, size: 30),
            const SizedBox(width: 15),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ExerciseDetailPage extends StatefulWidget {
  final String title;
  final String gifPath;
  final bool hasTimer;

  const ExerciseDetailPage({
    super.key,
    required this.title,
    required this.gifPath,
    required this.hasTimer,
  });

  @override
  State<ExerciseDetailPage> createState() => _ExerciseDetailPageState();
}

class _ExerciseDetailPageState extends State<ExerciseDetailPage> {

  int seconds = 20;
  Timer? timer;
  bool running = false;

  void startTimer() {
    if (running) return;

    setState(() {
      running = true;
      seconds = 20;
    });

    timer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (seconds > 0) {
        setState(() => seconds--);
      } else {
        t.cancel();
        setState(() => running = false);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Done! 👁")),
        );
      }
    });
  }

  void resetTimer() {
    timer?.cancel();
    setState(() {
      seconds = 20;
      running = false;
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  /// 🔥 FIX: Handles GIF + MP4
  Widget buildMedia() {
    if (widget.gifPath.endsWith(".mp4")) {
      return VideoPlayerWidget(videoPath: widget.gifPath);
    } else {
      return ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Image.asset(
          widget.gifPath,
          height: 280,
          fit: BoxFit.cover,
        ),
      );
    }
  }

  String getDescription() {
    switch (widget.title) {
      case "20-20-20 Rule":
        return "This rule helps reduce eye strain caused by screens. Every 20 minutes, look at something 20 feet away for 20 seconds to relax your eyes.";

      case "Palm Relaxation":
        return "A calming technique where warm palms gently cover closed eyes. It relaxes eye muscles and improves blood circulation.";

      case "Blinking Exercise":
        return "Frequent blinking keeps eyes hydrated and prevents dryness. It refreshes tear film and reduces irritation from screen usage.";

      case "Eye Movement":
        return "Moving eyes in different directions strengthens muscles and improves flexibility. It helps reduce fatigue and enhances coordination.";

      case "Focus Zooming":
        return "This exercise improves focus by shifting gaze between near and far objects. It strengthens eye muscles and enhances clarity.";

      case "Thumb Exercise":
        return "Tracking your thumb while moving it closer and farther improves focus control and coordination between eyes and brain.";

      default:
        return "";
    }
  }

  List<String> getSteps() {
    switch (widget.title) {
      case "20-20-20 Rule":
        return [
          "Sit comfortably",
          "Look at distant object",
          "Focus for 20 seconds",
          "Repeat every 20 minutes"
        ];

      case "Palm Relaxation":
        return [
          "Rub palms together",
          "Close your eyes",
          "Place palms gently",
          "Relax for 20–30 seconds"
        ];

      case "Blinking Exercise":
        return [
          "Blink rapidly",
          "Close eyes briefly",
          "Repeat 3–4 times"
        ];

      case "Eye Movement":
        return [
          "Look up and down",
          "Move left and right",
          "Rotate eyes slowly"
        ];

      case "Focus Zooming":
        return [
          "Look far away",
          "Shift to near object",
          "Repeat slowly"
        ];

      case "Thumb Exercise":
        return [
          "Extend arm",
          "Focus on thumb",
          "Move closer and away"
        ];

      default:
        return [];
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF1E3C72),

      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [

            /// 🔥 FIXED MEDIA (GIF + VIDEO)
            buildMedia(),

            const SizedBox(height: 20),

            if (widget.hasTimer)
              Column(
                children: [
                  Text(
                    "$seconds sec",
                    style: GoogleFonts.poppins(
                      fontSize: 36,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 10),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      ElevatedButton(
                        onPressed: startTimer,
                        child: const Text("Start"),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed: resetTimer,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                        ),
                        child: const Text("Reset"),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),
                ],
              ),

            Text(
              getDescription(),
              style: GoogleFonts.poppins(
                color: Colors.white70,
                fontSize: 16,
              ),
            ),

            const SizedBox(height: 20),

            Text(
              "Steps:",
              style: GoogleFonts.poppins(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.w600,
              ),
            ),

            const SizedBox(height: 10),

            ...getSteps().map(
                  (step) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(
                  "• $step",
                  style: GoogleFonts.poppins(
                    color: Colors.white70,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 🎥 VIDEO PLAYER (FOR MP4)
class VideoPlayerWidget extends StatefulWidget {
  final String videoPath;

  const VideoPlayerWidget({super.key, required this.videoPath});

  @override
  State<VideoPlayerWidget> createState() => _VideoPlayerWidgetState();
}

class _VideoPlayerWidgetState extends State<VideoPlayerWidget> {
  late VideoPlayerController _controller;

  @override
  void initState() {
    super.initState();

    _controller = VideoPlayerController.asset(widget.videoPath)
      ..initialize().then((_) {
        setState(() {});
        _controller.setLooping(true);
        _controller.play();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (!_controller.value.isInitialized) {
      return const SizedBox(
        height: 280,
        child: Center(child: CircularProgressIndicator()),
      );
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(20),
      child: SizedBox(
        height: 280,
        child: AspectRatio(
          aspectRatio: _controller.value.aspectRatio,
          child: VideoPlayer(_controller),
        ),
      ),
    );
  }
}