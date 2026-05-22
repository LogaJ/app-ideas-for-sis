import 'package:flutter/material.dart';

import 'models/task.dart';
import 'services/task_repository.dart';
import 'state/app_state.dart';
import 'ui/screens/home_shell.dart';

class LifeInboxApp extends StatefulWidget {
  const LifeInboxApp({super.key});

  @override
  State<LifeInboxApp> createState() => _LifeInboxAppState();
}

class _LifeInboxAppState extends State<LifeInboxApp> {
  late final AppState _state;

  @override
  void initState() {
    super.initState();
    _state = AppState(repository: TaskRepository())..load();
  }

  @override
  void dispose() {
    _state.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Life Inbox',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF7C3AED)),
        useMaterial3: true,
      ),
      home: AnimatedBuilder(
        animation: _state,
        builder: (context, _) => HomeShell(state: _state),
      ),
    );
  }
}
