
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/chapter_room.dart'; // FIXED: Correct package import

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final List<int> _days = List.generate(9, (index) => index + 1);
  bool _isDeleteMode = false;

  final List<Color> _colorPalette = [
    const Color(0xFF8E44AD), const Color(0xFFE91E63), const Color(0xFFF39C12),
    const Color(0xFF27AE60), const Color(0xFF2980B9), const Color(0xFF1ABC9C),
    const Color(0xFFD81B60), const Color(0xFFF1C40F), const Color(0xFF3F51B5),
  ];

  void _addDay() => setState(() => _days.add(_days.length + 1));

  void _toggleDeleteMode() => setState(() => _isDeleteMode = !_isDeleteMode);

  void _showDeleteConfirmation(int day) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text(
            'Confirm Deletion',
            style: TextStyle(color: Colors.black87), // Explicitly set text color
          ),
          content: Text(
            'Are you sure you want to delete Day $day?',
            style: const TextStyle(color: Colors.black87), // Explicitly set text color
          ),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                setState(() {
                  _days.remove(day);
                  if (_days.isEmpty) {
                    _isDeleteMode = false; // Exit delete mode if no items are left
                  }
                });
                Navigator.of(context).pop();
              },
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFDFDFD),
      appBar: AppBar(title: const Text('My Dashboard Studio'), elevation: 4),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _toggleDeleteMode,
            backgroundColor: _isDeleteMode ? Colors.red.shade700 : _colorPalette[2],
            heroTag: 'delete_button',
            child: Icon(_isDeleteMode ? Icons.close : Icons.delete, color: Colors.white),
          ),
          const SizedBox(width: 16),
          FloatingActionButton(
            onPressed: _addDay,
            backgroundColor: Colors.deepPurple,
            heroTag: 'add_button',
            child: const Icon(Icons.add, color: Colors.white),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, crossAxisSpacing: 16, mainAxisSpacing: 16, childAspectRatio: 4 / 5,
        ),
        itemCount: _days.length,
        itemBuilder: (context, index) {
          final day = _days[index];
          final color = _colorPalette[index % _colorPalette.length];

          return BlueprintCard(
            key: ValueKey(day), // Add key for stable state management
            day: day,
            color: color,
            isDeleteMode: _isDeleteMode,
            onTap: () {
              if (_isDeleteMode) {
                _showDeleteConfirmation(day);
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => ChapterRoomScreen(day: day)),
                );
              }
            },
          );
        },
      ),
    );
  }
}

class BlueprintCard extends StatefulWidget {
  final int day;
  final Color color;
  final bool isDeleteMode;
  final VoidCallback onTap;

  const BlueprintCard({
    super.key,
    required this.day,
    required this.color,
    required this.isDeleteMode,
    required this.onTap,
  });

  @override
  State<BlueprintCard> createState() => _BlueprintCardState();
}

class _BlueprintCardState extends State<BlueprintCard> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _animation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800), // Slower, more subtle pulse
    );
    _animation = Tween<double>(begin: 1.0, end: 0.95).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    if (widget.isDeleteMode) {
      _controller.repeat(reverse: true); // Start animation if already in delete mode
    }
  }

  @override
  void didUpdateWidget(covariant BlueprintCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDeleteMode != oldWidget.isDeleteMode) {
      if (widget.isDeleteMode) {
        _controller.repeat(reverse: true); // Start pulsing
      } else {
        _controller.stop();
        _controller.forward(); // Animate back to normal size
      }
    }
  }

  @override
  void dispose() {
    _controller.dispose(); // IMPORTANT: Dispose controller to avoid memory leaks
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final Color brightColor = HSLColor.fromColor(widget.color).withLightness(0.85).toColor();
    final Color baseColor = HSLColor.fromColor(widget.color).withLightness(0.6).toColor();

    return GestureDetector(
      onTap: widget.onTap,
      child: ScaleTransition(
        scale: _animation,
        child: Container(
          decoration: BoxDecoration(
            gradient: RadialGradient(
              center: Alignment.bottomRight, radius: 1.5, colors: [brightColor, baseColor], stops: const [0.0, 1.0],
            ),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                // FIXED: Deprecated `withOpacity` replaced
                color: Colors.black.withAlpha(51), // 0.2 opacity
                spreadRadius: 1,
                blurRadius: 15,
                offset: const Offset(4, 4),
              ),
            ],
          ),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // FIXED: Deprecated `withOpacity` replaced
                Text('${widget.day}', style: GoogleFonts.oswald(fontSize: 42, fontWeight: FontWeight.w400, color: Colors.white.withAlpha(230), height: 1.0)), // 0.9 opacity
                // FIXED: Deprecated `withOpacity` replaced
                Text('DAY', style: GoogleFonts.lato(fontSize: 12, fontWeight: FontWeight.w400, color: Colors.white.withAlpha(204), letterSpacing: 2.5)), // 0.8 opacity
              ],
            ),
          ),
        ),
      ),
    );
  }
}
