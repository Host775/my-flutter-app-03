
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:myapp/theme_provider.dart';
import 'package:myapp/my_tasks_dashboard.dart';
import 'package:myapp/search_screen.dart';
import 'package:myapp/chapter_data.dart';
import 'package:myapp/chapter_viewer_screen.dart';
import 'package:myapp/meditation_screen.dart';
import 'package:myapp/audiobook_screen.dart';
import 'package:flutter_web_plugins/url_strategy.dart';

// A new provider to manage the state of the drawer
class DrawerState with ChangeNotifier {
  bool _shouldOpenDrawer = false;

  bool get shouldOpenDrawer => _shouldOpenDrawer;

  void setShouldOpenDrawer(bool value) {
    _shouldOpenDrawer = value;
    if (value) {
      notifyListeners();
    }
  }
}


// 1. Define the router
final GoRouter _router = GoRouter(
  routes: <RouteBase>[
    GoRoute(
      path: '/',
      builder: (BuildContext context, GoRouterState state) {
        return const HomePage();
      },
      routes: <RouteBase>[
        GoRoute(
          path: 'dashboard',
          builder: (BuildContext context, GoRouterState state) {
            return const MyTasksDashboard();
          },
        ),
        GoRoute(
          path: 'meditation',
          builder: (BuildContext context, GoRouterState state) {
            return const MeditationScreen();
          },
        ),
        GoRoute(
          path: 'audiobook',
          builder: (BuildContext context, GoRouterState state) {
            return const AudiobookScreen();
          },
        ),
        GoRoute(
          path: 'chapter/:index',
          builder: (BuildContext context, GoRouterState state) {
            final int index = int.parse(state.pathParameters['index']!);
            final chapter = allChapters[index];
            return ChapterViewerScreen(chapter: chapter, chapterIndex: index);
          },
        ),
        GoRoute(
          path: 'search',
          builder: (BuildContext context, GoRouterState state) {
            return const SearchScreen();
          },
        ),
      ],
    ),
  ],
);

class AppDrawer extends StatefulWidget {
  const AppDrawer({super.key});

  @override
  State<AppDrawer> createState() => _AppDrawerState();
}

class _AppDrawerState extends State<AppDrawer> {
  Timer? _manualExpansionTimer;
  bool _isExpanded = false;

  @override
  void initState() {
    super.initState();
    // Auto-demo timer
    Timer(const Duration(seconds: 1), () {
      if (mounted) {
        setState(() => _isExpanded = true);
        Timer(const Duration(seconds: 4), () {
          if (mounted && (_manualExpansionTimer == null || !_manualExpansionTimer!.isActive)) {
            setState(() => _isExpanded = false);
          }
        });
      }
    });
  }

  @override
  void dispose() {
    _manualExpansionTimer?.cancel();
    super.dispose();
  }

  void _onExpansionChanged(bool isExpanded) {
    setState(() {
      _isExpanded = isExpanded;
    });
    _manualExpansionTimer?.cancel();
    if (isExpanded) {
      _manualExpansionTimer = Timer(const Duration(seconds: 10), () {
        if (mounted) {
          setState(() => _isExpanded = false);
        }
      });
    }
  }

  Future<void> _navigateTo(BuildContext context, String route) async {
    // Close the drawer first
    Navigator.pop(context);
    // Navigate and set the flag to reopen the drawer on return
    Provider.of<DrawerState>(context, listen: false).setShouldOpenDrawer(true);
    await context.push(route);
  }


  @override
  Widget build(BuildContext context) {
    final iconColor = Theme.of(context).brightness == Brightness.dark 
      ? Colors.white70 
      : Colors.deepPurple;

    return Drawer(
      child: Column(
        children: [
          Container(
            height: 120.0,
            width: double.infinity,
            color: Colors.deepPurple,
            child: Center(
              child: Text(
                'Napoleon Hill',
                style: GoogleFonts.lato(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          ExpansionTile(
            initiallyExpanded: _isExpanded,
            onExpansionChanged: _onExpansionChanged,
            leading: Icon(Icons.folder_special_outlined, color: iconColor), // A neutral icon for the group
            title: Text(
              'Notebook / Meditation / Audiobook', // New descriptive label
              style: GoogleFonts.lato(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            trailing: Icon(
              _isExpanded ? Icons.arrow_drop_up : Icons.arrow_drop_down,
              color: iconColor,
            ),
            children: <Widget>[
              ListTile(
                leading: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Icon(Icons.dashboard_customize, color: iconColor), // Original icon
                ),
                title: Text(
                  'My Notebook', // New name for the original dashboard
                  style: GoogleFonts.lato(fontWeight: FontWeight.bold),
                ),
                onTap: () => _navigateTo(context, '/dashboard'),
              ),
              ListTile(
                leading: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Icon(Icons.self_improvement, color: iconColor),
                ),
                title: Text(
                  'My Meditation',
                  style: GoogleFonts.lato(fontWeight: FontWeight.bold),
                ),
                onTap: () => _navigateTo(context, '/meditation'),
              ),
              ListTile(
                leading: Padding(
                  padding: const EdgeInsets.only(left: 16.0),
                  child: Icon(Icons.headset, color: iconColor),
                ),
                title: Text(
                  'My Audiobook',
                  style: GoogleFonts.lato(fontWeight: FontWeight.bold),
                ),
                onTap: () => _navigateTo(context, '/audiobook'),
              ),
            ],
          ),
          const Divider(),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: allChapters.length,
              itemBuilder: (context, index) {
                return ListTile(
                  title: Text(allChapters[index].title, style: GoogleFonts.lato()),
                  onTap: () => context.go('/chapter/$index'),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}


void main() {
  WidgetsFlutterBinding.ensureInitialized();
  setUrlStrategy(PathUrlStrategy());
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => ThemeProvider()),
        ChangeNotifierProvider(create: (context) => DrawerState()), // Add the new provider
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final ThemeData lightThemeBase = ThemeData.light();
    final ThemeData darkThemeBase = ThemeData.dark();

    return Consumer<ThemeProvider>(
      builder: (context, themeProvider, child) {
        return MaterialApp.router(
          title: 'Think and Grow Rich',
          routerConfig: _router, 
          theme: lightThemeBase.copyWith(
            primaryColor: Colors.deepPurple,
            brightness: Brightness.light,
            textTheme: GoogleFonts.latoTextTheme(lightThemeBase.textTheme),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.deepPurple,
              titleTextStyle: GoogleFonts.oswald(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              iconTheme: const IconThemeData(color: Colors.white),
            )
          ),
          darkTheme: darkThemeBase.copyWith(
            primaryColor: Colors.deepPurple,
            brightness: Brightness.dark,
            scaffoldBackgroundColor: const Color(0xFF121212),
            textTheme: GoogleFonts.latoTextTheme(darkThemeBase.textTheme),
            appBarTheme: AppBarTheme(
              backgroundColor: Colors.deepPurple,
              titleTextStyle: GoogleFonts.oswald(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white),
              iconTheme: const IconThemeData(color: Colors.white),
            )
          ),
          themeMode: themeProvider.themeMode,
          debugShowCheckedModeBanner: false,
        );
      },
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final drawerState = Provider.of<DrawerState>(context);
    if (drawerState.shouldOpenDrawer) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scaffoldKey.currentState?.openDrawer();
        drawerState.setShouldOpenDrawer(false); // Reset the flag
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeProvider = Provider.of<ThemeProvider>(context);
    return Scaffold(
      key: _scaffoldKey, // Assign the key to the Scaffold
      drawer: const AppDrawer(),
      appBar: AppBar(
        title: const FittedBox(
          fit: BoxFit.scaleDown,
          child: Text('Think and Grow Rich'),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.go('/search'),
          ),
          IconButton(
            icon: Icon(themeProvider.themeMode == ThemeMode.dark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => themeProvider.toggleTheme(),
            tooltip: 'Toggle Theme',
          ),
        ],
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              Text(
                'Welcome!',
                style: GoogleFonts.lato(fontSize: 28, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 10),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 40.0),
                child: Text(
                  'Use the menu to explore the chapters or your dashboard.',
                  textAlign: TextAlign.center,
                  style: GoogleFonts.lato(fontSize: 16, color: Colors.grey[600]),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
