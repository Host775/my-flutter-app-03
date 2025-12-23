
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:myapp/chapter_data.dart';
import 'package:myapp/chapter_viewer_screen.dart';
import 'package:provider/provider.dart';
import 'package:myapp/theme_provider.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  List<Chapter> _searchResults = [];
  bool _searched = false;

  void _performSearch(String query) {
    final lowerCaseQuery = query.toLowerCase();

    if (lowerCaseQuery.isEmpty) {
      setState(() {
        _searchResults = [];
        _searched = false;
      });
      return;
    }

    final results = <Chapter>[];

    for (final chapter in allChapters) {
      if (chapter.contentEnglish.toLowerCase().contains(lowerCaseQuery) ||
          chapter.contentHinglish.toLowerCase().contains(lowerCaseQuery) ||
          chapter.contentHindi.toLowerCase().contains(lowerCaseQuery)) {
        results.add(chapter);
      }
    }

    setState(() {
      _searchResults = results;
      _searched = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Search Chapters'),
        actions: [
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: TextField(
              controller: _searchController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Search for a word',
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.search),
                  onPressed: () => _performSearch(_searchController.text),
                ),
              ),
              onSubmitted: (value) => _performSearch(value),
            ),
          ),
          Expanded(
            child: _searchResults.isEmpty
                ? Center(
                    child: Text(
                      _searched
                          ? "No results found for '${_searchController.text}'"
                          : 'Enter a word to search within all chapters.',
                      style: GoogleFonts.lato(fontSize: 16, color: Colors.grey.shade600),
                      textAlign: TextAlign.center,
                    ),
                  )
                : ListView.builder(
                    itemCount: _searchResults.length,
                    itemBuilder: (context, index) {
                      final result = _searchResults[index];
                      final query = _searchController.text.toLowerCase();
                      
                      // Find which content has the query and generate a snippet
                      String contentToShow;
                      if (result.contentHinglish.toLowerCase().contains(query)) {
                        contentToShow = result.contentHinglish;
                      } else if (result.contentEnglish.toLowerCase().contains(query)) {
                        contentToShow = result.contentEnglish;
                      } else {
                        contentToShow = result.contentHindi;
                      }

                      final contentLower = contentToShow.toLowerCase();
                      final snippetIndex = contentLower.indexOf(query);
                      String snippet = '...';

                      if (snippetIndex != -1) {
                        int start = snippetIndex - 40;
                        if (start < 0) start = 0;
                        int end = snippetIndex + 40;
                        if (end > contentToShow.length) end = contentToShow.length;
                        snippet = contentToShow.substring(start, end);
                        if (start > 0) snippet = '...$snippet';
                        if (end < contentToShow.length) snippet = '$snippet...';
                      }

                      return Card(
                        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        child: ListTile(
                          title: Text(result.title, style: GoogleFonts.oswald(fontWeight: FontWeight.bold)),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 8.0),
                            child: Text(
                              snippet.replaceAll('\n', ' '),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          onTap: () {
                            // FIX: Find the index of the result in the global list
                            final chapterIndex = allChapters.indexOf(result);
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => ChapterViewerScreen(
                                  chapter: result,
                                  chapterIndex: chapterIndex, // Pass the correct index
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
