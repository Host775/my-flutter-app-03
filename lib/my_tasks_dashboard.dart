
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/chapter_room.dart';
import 'package:provider/provider.dart';
import 'package:myapp/theme_provider.dart';

class MyTasksDashboard extends StatefulWidget {
  const MyTasksDashboard({super.key});

  @override
  State<MyTasksDashboard> createState() => _MyTasksDashboardState();
}

class _MyTasksDashboardState extends State<MyTasksDashboard> {
  late List<int> _dayNumbers;
  bool _isDeleteMode = false;

  final List<Color> _colorPalette = [
    const Color(0xFF8E44AD), // Vibrant Purple
    const Color(0xFFE91E63), // Electric Pink
    const Color(0xFFF39C12), // Sunset Orange
    const Color(0xFF27AE60), // Emerald Green
    const Color(0xFF2980B9), // Electric Blue
    const Color(0xFF1ABC9C), // Turquoise
    const Color(0xFFD81B60), // Hot Pink
    const Color(0xFFF1C40F), // Sun Yellow
    const Color(0xFF3F51B5), // Royal Blue
  ];

  @override
  void initState() {
    super.initState();
    _dayNumbers = List.generate(14, (index) => index + 1);
  }

  void _addDay() {
    setState(() {
      int nextDay = (_dayNumbers.isEmpty ? 0 : _dayNumbers.last) + 1;
      _dayNumbers.add(nextDay);
    });
  }

  void _toggleDeleteMode() {
    setState(() {
      _isDeleteMode = !_isDeleteMode;
    });
  }

  void _showDeleteConfirmation(int day) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
          title: const Text('Confirm Deletion', style: TextStyle(color: Colors.black87)),
          content: Text('Are you sure you want to delete Day $day?', style: const TextStyle(color: Colors.black87)),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel', style: TextStyle(color: Colors.grey)),
              onPressed: () => Navigator.of(context).pop(),
            ),
            TextButton(
              child: const Text('Delete', style: TextStyle(color: Colors.red)),
              onPressed: () {
                setState(() {
                  _dayNumbers.remove(day);
                  _isDeleteMode = false;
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
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('My Dashboard Studio'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      floatingActionButton: Row(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          FloatingActionButton(
            onPressed: _toggleDeleteMode,
            backgroundColor: _isDeleteMode ? Colors.red.shade700 : const Color(0xFFF39C12), // Sunset Orange
            heroTag: 'delete_button',
            child: Icon(_isDeleteMode ? Icons.close : Icons.delete_outline),
          ),
          const SizedBox(width: 16),
          FloatingActionButton(
            onPressed: _addDay,
            heroTag: 'add_button',
            backgroundColor: Colors.deepPurple,
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 3, // 3-column layout
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 4 / 5, // Taller cards
        ),
        itemCount: _dayNumbers.length,
        itemBuilder: (context, index) {
          final day = _dayNumbers[index];
          final color = _colorPalette[day % _colorPalette.length];
          return BlueprintCard(
            key: ValueKey(day),
            day: day,
            baseColor: color,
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
  final Color baseColor;
  final bool isDeleteMode;
  final VoidCallback onTap;

  const BlueprintCard({
    super.key,
    required this.day,
    required this.baseColor,
    required this.isDeleteMode,
    required this.onTap,
  });

  @override
  State<BlueprintCard> createState() => _BlueprintCardState();
}

class _BlueprintCardState extends State<BlueprintCard> with TickerProviderStateMixin {
  late AnimationController _pulseController;
  late Animation<double> _pulseAnimation;
  late AnimationController _tapController;
  late Animation<double> _tapAnimation;

  @override
  void initState() {
    super.initState();
    _pulseController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _pulseAnimation = Tween<double>(begin: 1.0, end: 0.96).animate(CurvedAnimation(parent: _pulseController, curve: Curves.easeInOut));

    _tapController = AnimationController(vsync: this, duration: const Duration(milliseconds: 150));
    _tapAnimation = Tween<double>(begin: 1.0, end: 0.94).animate(CurvedAnimation(parent: _tapController, curve: Curves.easeOut));

    if (widget.isDeleteMode) {
      _pulseController.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(BlueprintCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.isDeleteMode != oldWidget.isDeleteMode) {
      if (widget.isDeleteMode) {
        _pulseController.repeat(reverse: true);
      } else {
        _pulseController.stop();
        _pulseController.animateTo(0.0, curve: Curves.easeOut);
      }
    }
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _tapController.dispose();
    super.dispose();
  }

  void _onTapDown(TapDownDetails details) => _tapController.forward();
  void _onTapUp(TapUpDetails details) => _tapController.reverse();
  void _onTapCancel() => _tapController.reverse();

  @override
  Widget build(BuildContext context) {
    final Color brightColor = Color.lerp(widget.baseColor, Colors.white, 0.4)!;

    return ScaleTransition(
      scale: _tapAnimation,
      child: GestureDetector(
        onTapDown: _onTapDown,
        onTapUp: _onTapUp,
        onTapCancel: _onTapCancel,
        onTap: widget.onTap,
        child: ScaleTransition(
          scale: _pulseAnimation,
          child: Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(24),
              gradient: RadialGradient(
                center: Alignment.bottomRight,
                radius: 1.5,
                colors: [brightColor, widget.baseColor],
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withAlpha(51), // FIX: Replaced withOpacity(0.2)
                  blurRadius: 15,
                  offset: const Offset(4, 4),
                ),
              ],
            ),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '${widget.day}',
                    style: GoogleFonts.oswald(
                      fontSize: 42,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withAlpha(230), // FIX: Replaced withOpacity(0.9)
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'DAY',
                    style: GoogleFonts.lato(
                      fontSize: 12,
                      fontWeight: FontWeight.w400,
                      color: Colors.white.withAlpha(204), // FIX: Replaced withOpacity(0.8)
                      letterSpacing: 2.5,
                    ),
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
