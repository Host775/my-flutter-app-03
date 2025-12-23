
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:myapp/chapter_data.dart';
import 'package:myapp/theme_provider.dart';
import 'package:myapp/audiobook_screen.dart';

enum Language { english, hinglish, hindi }

class ChapterViewerScreen extends StatefulWidget {
  final Chapter chapter;
  final int chapterIndex;

  const ChapterViewerScreen({
    super.key,
    required this.chapter,
    required this.chapterIndex,
  });

  @override
  State<ChapterViewerScreen> createState() => _ChapterViewerScreenState();
}

class _ChapterViewerScreenState extends State<ChapterViewerScreen> {
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 1;
  int _totalPages = 1;
  bool _showNextButton = false;
  Language _currentLanguage = Language.english;

  @override
  void initState() {
    super.initState();
    // Attaching the listener to the scroll controller
    _scrollController.addListener(_scrollListener);
    // Calculate total pages after the first frame is rendered
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateTotalPages();
    });
  }

  // This listener function is called every time the user scrolls
  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;

    // Logic for page counter
    final newPage = (position.pixels / position.viewportDimension).ceil() + 1;
    if (newPage != _currentPage) {
      setState(() {
        _currentPage = newPage;
      });
    }

    // New, precise logic for showing the "Next" button.
    // It shows exactly when the user hits the bottom of the scroll.
    final bool isAtBottom = position.pixels >= position.maxScrollExtent && !position.outOfRange;
    if (isAtBottom != _showNextButton) {
      setState(() {
        _showNextButton = isAtBottom;
      });
    }
  }

  void _calculateTotalPages() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final totalPages = (position.maxScrollExtent / position.viewportDimension).ceil() + 1;
    setState(() {
      _totalPages = totalPages > 0 ? totalPages : 1;
    });
  }

  // This function handles the navigation to the next chapter
  void _goToNextChapter() {
    // Check if there is a next chapter available
    if (widget.chapterIndex < allChapters.length - 1) {
      final nextChapterIndex = widget.chapterIndex + 1;

      // Using Navigator.push to add the new chapter screen to the stack
      // This makes the back button work automatically
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => ChapterViewerScreen(
            chapter: allChapters[nextChapterIndex],
            chapterIndex: nextChapterIndex,
          ),
        ),
      );
    }
  }

  String get _currentChapterContent {
    switch (_currentLanguage) {
      case Language.english:
        return widget.chapter.contentEnglish;
      case Language.hinglish:
        return widget.chapter.contentHinglish;
      case Language.hindi:
        return widget.chapter.contentHindi;
    }
  }

  @override
  void dispose() {
    _scrollController.removeListener(_scrollListener);
    _scrollController.dispose();
    super.dispose();
  }

  // This is the new, clean button widget
  Widget _buildNextChapterButton() {
    final isLastChapter = widget.chapterIndex >= allChapters.length - 1;

    // The button uses AnimatedOpacity for a smooth fade-in effect
    // It becomes visible only when it's not the last chapter and the user has scrolled to the bottom
    return AnimatedOpacity(
      opacity: _showNextButton && !isLastChapter ? 1.0 : 0.0,
      duration: const Duration(milliseconds: 300),
      child: ElevatedButton(
        // The `onPressed` is set to null when the button is not visible
        // This prevents any accidental taps while it's fading out
        onPressed: _showNextButton && !isLastChapter ? _goToNextChapter : null,
        style: ElevatedButton.styleFrom(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Next', style: GoogleFonts.lato(fontWeight: FontWeight.bold)),
            const SizedBox(width: 8),
            const Icon(Icons.arrow_forward_ios, size: 16),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.chapter.shortTitle, style: GoogleFonts.oswald(fontSize: 16)),
        titleSpacing: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.headset),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (context) => const AudiobookScreen()),
              );
            },
            tooltip: 'Open Audiobook',
          ),
          PopupMenuButton<Language>(
            onSelected: (Language newLanguage) {
              setState(() {
                _currentLanguage = newLanguage;
                WidgetsBinding.instance.addPostFrameCallback((_) => _calculateTotalPages());
              });
            },
            icon: const Icon(Icons.translate),
            tooltip: 'Change Language',
            itemBuilder: (BuildContext context) => <PopupMenuEntry<Language>>[
              PopupMenuItem<Language>(
                value: Language.english,
                child: Row(children: [
                  if (_currentLanguage == Language.english) ...[
                    Icon(Icons.check, color: isLightMode ? Colors.black : Colors.white),
                    const SizedBox(width: 8)
                  ],
                  const Text('English'),
                ]),
              ),
              PopupMenuItem<Language>(
                value: Language.hinglish,
                child: Row(children: [
                  if (_currentLanguage == Language.hinglish) ...[
                    Icon(Icons.check, color: isLightMode ? Colors.black : Colors.white),
                    const SizedBox(width: 8)
                  ],
                  const Text('Hinglish'),
                ]),
              ),
              PopupMenuItem<Language>(
                value: Language.hindi,
                child: Row(children: [
                  if (_currentLanguage == Language.hindi) ...[
                    Icon(Icons.check, color: isLightMode ? Colors.black : Colors.white),
                    const SizedBox(width: 8)
                  ],
                  const Text('Hindi'),
                ]),
              ),
            ],
          ),
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.only(bottom: 50.0),
            child: Scrollbar(
              thickness: 3.0,
              radius: const Radius.circular(10),
              child: SingleChildScrollView(
                controller: _scrollController,
                padding: const EdgeInsets.symmetric(horizontal: 16.0),
                child: Text(
                  _currentChapterContent,
                  style: GoogleFonts.lato(fontSize: 18, height: 1.6),
                ),
              ),
            ),
          ),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Material(
              elevation: 8.0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                color: Theme.of(context).cardColor,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Page $_currentPage of $_totalPages',
                      style: GoogleFonts.lato(fontSize: 14, fontWeight: FontWeight.bold),
                    ),
                    // Calling the new button widget here
                    _buildNextChapterButton(),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
