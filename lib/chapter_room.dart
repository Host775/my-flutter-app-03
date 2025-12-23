
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:myapp/theme_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

// This screen is now restored to its original purpose: a journaling space.
class ChapterRoomScreen extends StatefulWidget {
  final int day;

  const ChapterRoomScreen({super.key, required this.day});

  @override
  State<ChapterRoomScreen> createState() => _ChapterRoomScreenState();
}

class _ChapterRoomScreenState extends State<ChapterRoomScreen> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  final List<TextEditingController> _affirmationControllers = [TextEditingController()];
  final TextEditingController _notebookController = TextEditingController();
  final TextEditingController _visionController = TextEditingController();
  final TextEditingController _gratefulController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 700),
    );
    _fadeAnimation = CurvedAnimation(parent: _animationController, curve: Curves.easeIn);
    _animationController.forward();
    _loadData();
    _addListeners();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _notebookController.dispose();
    _visionController.dispose();
    _gratefulController.dispose();
    for (var controller in _affirmationControllers) {
      controller.dispose();
    }
    super.dispose();
  }

  void _addListeners() {
    _notebookController.addListener(() => _saveData('day_${widget.day}_notebook', _notebookController.text));
    _visionController.addListener(() => _saveData('day_${widget.day}_vision', _visionController.text));
    _gratefulController.addListener(() => _saveData('day_${widget.day}_grateful', _gratefulController.text));
    for (var controller in _affirmationControllers) {
      controller.addListener(_saveAffirmations);
    }
  }

  Future<void> _saveData(String key, String value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(key, value);
  }

  Future<void> _saveAffirmations() async {
    final prefs = await SharedPreferences.getInstance();
    final affirmations = _affirmationControllers.map((controller) => controller.text).toList();
    await prefs.setStringList('day_${widget.day}_affirmations', affirmations);
  }

  Future<void> _loadData() async {
    final prefs = await SharedPreferences.getInstance();
    // *** THE FIX IS HERE ***
    // We check if the widget is still in the tree before calling setState.
    // This prevents errors if the user navigates away before the data loads.
    if (mounted) {
      setState(() {
        _notebookController.text = prefs.getString('day_${widget.day}_notebook') ?? '';
        _visionController.text = prefs.getString('day_${widget.day}_vision') ?? '';
        _gratefulController.text = prefs.getString('day_${widget.day}_grateful') ?? '';

        final savedAffirmations = prefs.getStringList('day_${widget.day}_affirmations');
        if (savedAffirmations != null && savedAffirmations.isNotEmpty) {
          _affirmationControllers.clear();
          for (var text in savedAffirmations) {
            _affirmationControllers.add(TextEditingController(text: text));
          }
        }
      });
    }
  }

  void _addAffirmation() {
    if (_affirmationControllers.length < 10) {
      setState(() {
        final newController = TextEditingController();
        newController.addListener(_saveAffirmations);
        _affirmationControllers.add(newController);
      });
    }
  }

  void _removeAffirmation() {
    if (_affirmationControllers.length > 1) {
      setState(() {
        _affirmationControllers.last.dispose();
        _affirmationControllers.removeLast();
        _saveAffirmations();
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: Text('My Day ${widget.day}: Vision'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            children: [
              _buildTitledSection(
                icon: Icons.wb_sunny,
                iconColor: Colors.amber,
                title: 'My Notebook',
                child: TextField(
                  controller: _notebookController,
                  maxLines: 7,
                  decoration: const InputDecoration(hintText: 'Your thoughts for the day...', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(height: 24),
              _buildTitledSection(
                  title: 'Affirmations',
                  child: Column(
                    children: [
                      ..._affirmationControllers.map((controller) {
                        return Padding(
                          padding: const EdgeInsets.only(bottom: 8.0),
                          child: TextField(
                            controller: controller,
                            decoration: const InputDecoration(hintText: 'I am...', border: OutlineInputBorder()),
                          ),
                        );
                      }),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildClassicButton(icon: Icons.remove, onTap: _removeAffirmation),
                          const SizedBox(width: 16),
                          _buildClassicButton(icon: Icons.add, onTap: _addAffirmation),
                        ],
                      )
                    ],
                  )),
              const SizedBox(height: 24),
              _buildTitledSection(
                title: 'My Vision Script 🏠🚗💑',
                child: TextField(
                  controller: _visionController,
                  maxLines: 5,
                  decoration: const InputDecoration(hintText: 'Script your ideal future...', border: OutlineInputBorder()),
                ),
              ),
              const SizedBox(height: 24),
              _buildTitledSection(
                icon: Icons.favorite,
                iconColor: Colors.redAccent,
                title: 'I am Grateful For...',
                child: TextField(
                  controller: _gratefulController,
                  decoration: const InputDecoration(hintText: 'Today, I am grateful for...', border: OutlineInputBorder()),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildClassicButton({required IconData icon, required VoidCallback onTap}) {
    return Material(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(4),
        child: Padding(
          padding: const EdgeInsets.all(6.0),
          child: Icon(icon, size: 20),
        ),
      ),
    );
  }

  Widget _buildTitledSection({
    IconData? icon,
    Color? iconColor,
    required String title,
    required Widget child,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            if (icon != null) Icon(icon, color: iconColor, size: 20),
            if (icon != null) const SizedBox(width: 8),
            Text(title, style: GoogleFonts.lato(fontSize: 18, fontWeight: FontWeight.bold)),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    );
  }
}
