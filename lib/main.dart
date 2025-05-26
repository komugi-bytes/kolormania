import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';

// --- Game Configuration ---
const double gameHeight = 800.0; // Logical height of the game area
const double gameWidth = 400.0;  // Logical width of the game area
const double playerSize = 20.0;
const double obstacleSpeed = 1.0; // Radians per frame (adjust for difficulty)
const double gravity = 0.5;
const double jumpForce = -10.0;
const double colorSwitcherSize = 25.0;

// --- Game Colors ---
const List<Color> gameColors = [
  Colors.red,
  Colors.green,
  Colors.blue,
  Colors.yellow,
];

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ColorSwitch',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: false, // Keeping your original theme setting
        primarySwatch: Colors.brown,
        scaffoldBackgroundColor: Colors.black87, // Dark background for the game
      ),
      home: const GamePage(), // Changed from MyHomePage
    );
  }
}

// --- Game Objects ---
class Player {
  Offset position;
  double velocityY;
  Color color;
  int colorIndex;

  Player({required this.position, this.velocityY = 0.0})
      : colorIndex = Random().nextInt(gameColors.length),
        color = gameColors[Random().nextInt(gameColors.length)];

  void jump() {
    velocityY = jumpForce;
  }

  void update() {
    velocityY += gravity;
    position = Offset(position.dx, position.dy + velocityY);
  }

  void changeColor() {
    int newIndex;
    do {
      newIndex = Random().nextInt(gameColors.length);
    } while (newIndex == colorIndex); // Ensure new color is different
    colorIndex = newIndex;
    color = gameColors[colorIndex];
  }

  Rect get rect => Rect.fromCircle(center: position, radius: playerSize / 2);
}

// Simplified obstacle (a rotating circle with 4 colored segments)
class Obstacle {
  Offset position;
  double radius;
  double rotation; // In radians
  List<Color> segmentColors; // Should have 4 colors

  Obstacle({required this.position, this.radius = 70.0, this.rotation = 0.0})
      : segmentColors = List.from(gameColors)..shuffle(); // Shuffle colors for variety

  void update() {
    rotation += obstacleSpeed * 0.02; // Adjust multiplier for speed
  }

  Rect get rect => Rect.fromCircle(center: position, radius: radius);
}

class ColorSwitcher {
  Offset position;
  bool collected = false;

  ColorSwitcher({required this.position});

  Rect get rect =>
      Rect.fromCircle(center: position, radius: colorSwitcherSize / 2);
}

// --- Game Page ---
class GamePage extends StatefulWidget {
  const GamePage({super.key});

  @override
  State<GamePage> createState() => _GamePageState();
}

class _GamePageState extends State<GamePage>
    with SingleTickerProviderStateMixin {
  late Player player;
  List<Obstacle> obstacles = [];
  List<ColorSwitcher> colorSwitchers = [];
  late Timer gameLoop;
  double gameCameraY = 0.0; // To make the camera follow the player upwards
  int score = 0;
  bool gameOver = false;

  // For controlling the game loop with AnimationController for smoother animations
  late AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 1), // Duration doesn't really matter here
    )..addListener(_updateGame); // Call _updateGame on every tick

    startGame();
  }

  void startGame() {
    player = Player(position: Offset(gameWidth / 2, gameHeight * 0.75));
    obstacles = [];
    colorSwitchers = [];
    gameCameraY = 0.0;
    score = 0;
    gameOver = false;
    _generateInitialObstacles();
    _controller.repeat(); // Starts the game loop
  }

  void _generateInitialObstacles() {
    // Generate a few obstacles to start
    for (int i = 0; i < 3; i++) {
      _addObstacle(initialY: gameHeight * 0.5 - i * 250.0);
    }
  }

  void _addObstacle({double? initialY}) {
    double yPos = initialY ?? obstacles.last.position.dy - 300.0; // Place new obstacles above the last
    obstacles.add(
      Obstacle(position: Offset(gameWidth / 2, yPos)),
    );
    // Add a color switcher slightly above the obstacle
    colorSwitchers.add(
      ColorSwitcher(position: Offset(gameWidth / 2, yPos - obstacles.last.radius - 50)),
    );
  }

  void _updateGame() {
    if (gameOver) return;

    setState(() {
      player.update();

      // Camera follows player
      if (player.position.dy < gameCameraY + gameHeight * 0.3) {
        gameCameraY = player.position.dy - gameHeight * 0.3;
      }

      // Check for game over (out of bounds)
      if (player.position.dy - gameCameraY > gameHeight + playerSize || // Fell down
          player.position.dy - gameCameraY < -playerSize * 5) { // Went too high without scoring (edge case)
        _endGame();
        return;
      }


      // Update and check collisions with obstacles
      for (var obstacle in obstacles) {
        obstacle.update();
        if (player.rect.overlaps(obstacle.rect)) {
          // More precise collision with segments needed for real game
          // This is a simplified check: assumes player hits a segment
          // A real check would involve calculating angle and segment color
          bool safePass = false;
          // Determine which segment the player is trying to pass through
          // This is a very basic approximation
          double angle = (atan2(player.position.dy - obstacle.position.dy,
              player.position.dx - obstacle.position.dx) -
              obstacle.rotation) % (2 * pi);
          if (angle < 0) angle += 2 * pi;

          int segmentIndex = (angle / (pi / 2)).floor(); // 4 segments

          if (segmentIndex >= 0 && segmentIndex < obstacle.segmentColors.length) {
            if (player.color == obstacle.segmentColors[segmentIndex]) {
              safePass = true; // Placeholder for actual scoring logic
            }
          }


          if (!safePass) {
            _endGame();
            return;
          }
        }
      }

      // Check collisions with color switchers
      for (var switcher in List.from(colorSwitchers)) { // Iterate on a copy
        if (!switcher.collected && player.rect.overlaps(switcher.rect)) {
          player.changeColor();
          switcher.collected = true;
          score++;
          // Remove collected switcher visually or entirely
          colorSwitchers.remove(switcher);
        }
      }


      // Remove off-screen obstacles and add new ones
      obstacles.removeWhere((o) => o.position.dy - gameCameraY > gameHeight + o.radius);
      colorSwitchers.removeWhere((cs) => cs.position.dy - gameCameraY > gameHeight + colorSwitcherSize && !cs.collected);


      if (obstacles.isEmpty || obstacles.last.position.dy - gameCameraY > gameHeight * 0.3) {
        _addObstacle(initialY: (obstacles.isEmpty ? gameCameraY - 100 : obstacles.last.position.dy - 300));
      }
    });
  }

  void _endGame() {
    gameOver = true;
    _controller.stop();
    // Show Game Over Dialog
    showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            title: const Text('Game Over'),
            content: Text('Your Score: $score'),
            actions: <Widget>[
              TextButton(
                child: const Text('Restart'),
                onPressed: () {
                  Navigator.of(context).pop();
                  startGame();
                },
              ),
            ],
          );
        });
  }

  @override
  void dispose() {
    _controller.dispose(); // Dispose AnimationController
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Use LayoutBuilder to get constraints for positioning and scaling
    return LayoutBuilder(builder: (context, constraints) {
      // Simple scaling for responsiveness (optional, can be more sophisticated)
      final double screenWidth = constraints.maxWidth;
      final double scale = screenWidth / gameWidth;

      return Scaffold(
        body: GestureDetector(
          onTap: () {
            if (!gameOver) {
              player.jump();
            } else {
              startGame(); // Allow restart on tap if game is over
            }
          },
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: Theme.of(context).scaffoldBackgroundColor,
            child: Stack(
              alignment: Alignment.center,
              children: [
                // Game elements are positioned using a Transform.translate
                // to simulate camera movement.
                Transform.translate(
                  offset: Offset(0, -gameCameraY * scale), // Apply scaling to camera
                  child: SizedBox(
                    width: gameWidth * scale,
                    height: gameHeight * scale * 2, // Make it taller to allow scrolling up
                    child: Stack(
                      children: [
                        // --- Draw Player ---
                        Positioned(
                          left: (player.position.dx - playerSize / 2) * scale,
                          top: (player.position.dy - playerSize / 2) * scale,
                          child: Container(
                            width: playerSize * scale,
                            height: playerSize * scale,
                            decoration: BoxDecoration(
                              color: player.color,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),

                        // --- Draw Obstacles ---
                        ...obstacles.map((obstacle) {
                          return Positioned(
                            left: (obstacle.position.dx - obstacle.radius) * scale,
                            top: (obstacle.position.dy - obstacle.radius) * scale,
                            child: Transform.rotate(
                              angle: obstacle.rotation,
                              child: CustomPaint(
                                size: Size(obstacle.radius * 2 * scale,
                                    obstacle.radius * 2 * scale),
                                painter: ObstaclePainter(
                                    colors: obstacle.segmentColors,
                                    strokeWidth: 15.0 * scale),
                              ),
                            ),
                          );
                        }).toList(),

                        // --- Draw Color Switchers ---
                        ...colorSwitchers.where((cs) => !cs.collected).map((switcher) {
                          return Positioned(
                            left: (switcher.position.dx - colorSwitcherSize / 2) * scale,
                            top: (switcher.position.dy - colorSwitcherSize / 2) * scale,
                            child: Container(
                              width: colorSwitcherSize * scale,
                              height: colorSwitcherSize * scale,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                // Simple visual for switcher: could be an icon or animation
                                gradient: SweepGradient(
                                  colors: gameColors,
                                ),
                              ),
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                ),
                // --- Score Display ---
                Positioned(
                  top: 50,
                  child: Text(
                    'Score: $score',
                    style: const TextStyle(
                        fontSize: 24,
                        color: Colors.white,
                        fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }
}


// --- Custom Painter for Obstacles ---
class ObstaclePainter extends CustomPainter {
  final List<Color> colors; // Should be 4 colors
  final double strokeWidth;

  ObstaclePainter({required this.colors, this.strokeWidth = 15.0});

  @override
  void paint(Canvas canvas, Size size) {
    final Paint paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;

    final Rect rect = Rect.fromLTWH(
        strokeWidth / 2, strokeWidth / 2, size.width - strokeWidth, size.height - strokeWidth);
    const double sweepAngle = pi / 2; // 90 degrees for each of 4 segments

    for (int i = 0; i < colors.length; i++) {
      paint.color = colors[i];
      canvas.drawArc(rect, i * sweepAngle, sweepAngle, false, paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) {
    return false; // Can be optimized if colors or strokeWidth changes
  }
}