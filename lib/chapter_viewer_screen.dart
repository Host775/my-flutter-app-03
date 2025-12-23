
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
    _scrollController.addListener(_scrollListener);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _calculateTotalPages();
    });
  }

  void _scrollListener() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    final newPage = (position.pixels / position.viewportDimension).ceil() + 1;
    if (newPage != _currentPage) {
      setState(() {
        _currentPage = newPage;
      });
    }
    final shouldShowNextButton = position.maxScrollExtent - position.pixels < 100;
    if (shouldShowNextButton != _showNextButton) {
      setState(() {
        _showNextButton = shouldShowNextButton;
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

  void _goToNextChapter() {
    if (widget.chapterIndex < allChapters.length - 1) {
      final nextChapterIndex = widget.chapterIndex + 1;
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

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    final isLightMode = Theme.of(context).brightness == Brightness.light;
    final isLastChapter = widget.chapterIndex >= allChapters.length - 1;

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
            child: Scrollbar( // Added Scrollbar widget
              thickness: 3.0, // Made it very thin
              radius: const Radius.circular(10), // Optional: rounded corners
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
                    if (!isLastChapter)
                      AnimatedOpacity(
                        opacity: _showNextButton ? 1.0 : 0.0,
                        duration: const Duration(milliseconds: 300),
                        child: ElevatedButton(
                          onPressed: _goToNextChapter,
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
                      ),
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
