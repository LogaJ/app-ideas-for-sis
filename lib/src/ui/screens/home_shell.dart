import 'package:flutter/material.dart';
import 'package:speech_to_text/speech_to_text.dart';

import '../../state/app_state.dart';
import 'inbox_screen.dart';
import 'planner_screen.dart';
import 'settings_screen.dart';
import 'tasks_screen.dart';

class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.state});

  final AppState state;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  final SpeechToText _speech = SpeechToText();

  Future<void> _toggleListening() async {
    final state = widget.state;

    if (state.listening) {
      await _speech.stop();
      state.setListening(false);
      state.processTranscript();
      return;
    }

    final available = await _speech.initialize(
      onError: (e) {
        state.setCaptureError(e.errorMsg);
        state.setListening(false);
      },
      onStatus: (s) {
        if (s == 'done' || s == 'notListening') {
          state.setListening(false);
          state.processTranscript();
        }
      },
    );

    if (!available) {
      state.setCaptureError('Speech recognition unavailable or mic permission denied.');
      return;
    }

    state.setCaptureError(null);
    state.setListening(true);
    await _speech.listen(
      onResult: (result) {
        state.setTranscript(result.recognizedWords);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      InboxScreen(state: widget.state, onToggleListening: _toggleListening),
      TasksScreen(state: widget.state),
      const PlannerScreen(),
      const SettingsScreen(),
    ];

    return Scaffold(
      body: pages[widget.state.selectedTab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: widget.state.selectedTab,
        onDestinationSelected: widget.state.setTab,
        destinations: const [
          NavigationDestination(icon: Icon(Icons.inbox_outlined), label: 'Inbox'),
          NavigationDestination(icon: Icon(Icons.check_circle_outline), label: 'Tasks'),
          NavigationDestination(icon: Icon(Icons.calendar_month_outlined), label: 'Planner'),
          NavigationDestination(icon: Icon(Icons.settings_outlined), label: 'Settings'),
        ],
      ),
    );
  }
}
