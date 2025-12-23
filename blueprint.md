
# Blueprint: "Think and Grow Rich" Flutter App

This document outlines the architecture, features, and design principles of the "Think and Grow Rich" Flutter application.

## 1. Overview

A feature-rich, mobile-first Flutter application that provides an interactive and multilingual experience for Napoleon Hill's classic book, "Think and Grow Rich." The app offers reading, listening (audiobook), and progress tracking features with a clean, modern, and accessible design.

## 2. Core Features & Implementation

### 2.1. Navigation (`go_router`)

*   **Declarative Routing:** The app uses the `go_router` package for a robust, URL-based navigation system. This is ideal for deep linking and maintaining a clear navigational structure.
*   **Routes:**
    *   `/`: Home Page (`HomePage`)
    *   `/dashboard`: User's progress dashboard (`MyTasksDashboard`).
    *   `/meditation`: Meditation audio player screen (`MeditationScreen`).
    *   `/audiobook`: Main audiobook player screen (`AudiobookScreen`).
    *   `/chapter/:index`: The main screen for reading a specific chapter (`ChapterViewerScreen`).
    *   `/search`: A dedicated search screen (`SearchScreen`).
*   **Navigation UI:** A comprehensive `Drawer` (`AppDrawer`) provides easy access to all chapters and main sections of the app.

### 2.2. Theming & UI (`provider`)

*   **Material 3 Design:** The app adheres to modern Material 3 design principles.
*   **Custom Fonts:** `google_fonts` package is used, primarily with `Lato` for body text and `Oswald` for titles, ensuring a unique and readable typographic style.
*   **Light/Dark Mode Toggle:**
    *   Implemented using the `provider` package (`ThemeProvider`).
    *   A state change in `ThemeProvider` rebuilds `MaterialApp` with the new theme (`ThemeMode.light` or `ThemeMode.dark`).
    *   The toggle button is present in the main `AppBar` and the `ChapterViewerScreen` `AppBar` for easy access.
*   **Color Scheme:** A consistent and visually appealing color scheme centered around `Colors.deepPurple`.

### 2.3. Reading Experience (`ChapterViewerScreen`)

*   **Layout:** `Scaffold` with a feature-rich `AppBar` and a scrollable `Markdown` body.
*   **AppBar:**
    *   **Dynamic Title Display:**
        *   **Inside Chapter:** The `AppBar` displays a shorter, more impactful title (e.g., "1: Power of Thought") using a dedicated `shortTitle` field from the `Chapter` data model. This enhances the reading focus.
        *   **Outside (Menu):** The navigation drawer continues to show the full, descriptive title (e.g., "Chapter 1: Power of Thought").
    *   **Actions:**
        *   **Language Toggle:** A `PopupMenuButton` that allows switching between **English, Hinglish, and Hindi**. An `Icon(Icons.check)` indicates the currently selected language. The content in the body instantly and smoothly updates.
        *   **Theme Toggle:** The same dark/light mode toggle from the `HomePage`.
        *   **Audiobook Icon:** A `headset` icon. Tapping this will navigate the user to the `AudiobookScreen`.
*   **Body:**
    *   The chapter content is rendered beautifully using `flutter_markdown_plus`, allowing for rich text formatting.
    *   The text is displayed in the highly-readable `Lato` font.
*   **Pagination & Progress:**
    *   A custom pagination system is implemented at the bottom, showing the user's current page (`Page X of Y`).
    *   A "Next" button appears dynamically when the user scrolls to the end of a chapter, allowing seamless navigation to the next one.

### 2.4. Audio Features

*   **Meditation Player (`MeditationScreen`):**
    *   **UI:** A `ListView` of `Card`s, each representing a relaxing audio track.
    *   **Audio Engine:** Uses the `just_audio` package for robust audio playback.
    *   **State Management:** Manages play/pause state and highlights the currently playing track. The UI updates reactively based on the `AudioPlayer`'s state streams.
    *   **Error Handling:** Implements a retry mechanism to handle potential asset loading delays, ensuring a reliable playback experience on the web.
    *   **Controls:** Includes a minimalist player with a progress slider, duration display, and a loop toggle button.
*   **Audiobook Player (`AudiobookScreen`):**
    *   A dedicated screen for listening to the full audiobook.

### 2.5. Data Structure (`chapter_data.dart`)

*   **`Chapter` Class:** A simple, immutable data model defines the structure for each chapter:
    *   `title`: The full title, used in navigation menus.
    *   `shortTitle`: A concise version of the title for display within the `ChapterViewerScreen`.
    *   `contentEnglish`: The chapter content in English.
    *   `contentHinglish`: The chapter content in Hinglish.
    *   `contentHindi`: The chapter content in Hindi.
*   **`allChapters` List:** A global list holds all the chapter data for the application.

## 3. Current Task: Dynamic Chapter Title Display

**Objective:** Enhance the user experience by displaying different title formats in the navigation menu versus the chapter reading screen.

**Plan:**

1.  **[Done]** Update the `Chapter` data model in `lib/chapter_data.dart` to include a new field: `shortTitle`.
2.  **[Done]** Populate the `shortTitle` field for each chapter in the `allChapters` list with the concise format (e.g., "1: Power of Thought").
3.  **[Done]** Modify `lib/chapter_viewer_screen.dart`: Update the `AppBar`'s `Text` widget to use `widget.chapter.shortTitle`.
4.  **[Done]** Verify that `lib/main.dart` (specifically the `AppDrawer` widget) still uses `allChapters[index].title` to ensure the full titles are displayed in the navigation menu.

This approach cleanly separates the display logic from the data, making the code more maintainable and scalable.
