
import 'package:flutter/material.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';

class ChapterScreen extends StatelessWidget {
  final String chapterTitle;
  final String chapterContent;

  const ChapterScreen({
    super.key,
    required this.chapterTitle,
    required this.chapterContent,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(chapterTitle),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Markdown(
          data: chapterContent,
          styleSheet: MarkdownStyleSheet.fromTheme(Theme.of(context)).copyWith(
            h2: Theme.of(context).textTheme.headlineLarge,
            h3: Theme.of(context).textTheme.headlineMedium,
            p: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ),
    );
  }
}
