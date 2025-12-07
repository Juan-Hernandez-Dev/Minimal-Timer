import 'package:flutter/material.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/services.dart';
import 'dart:async';
import 'package:audioplayers/audioplayers.dart';
import 'package:permission_handler/permission_handler.dart';

void main() {
  runApp(const MinimalistTimerApp());
}

class MinimalistTimerApp extends StatelessWidget {
  const MinimalistTimerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Minimalist Timer',
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        useMaterial3: true,
      ),
      home: const MainScreen(),
      debugShowCheckedModeBanner: false,
    );
  }
}

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: Column(
        children: [
          SafeArea(
            bottom: false,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              child: TabBar(
                controller: _tabController,
                indicatorColor: Colors.white,
                labelColor: Colors.white,
                unselectedLabelColor: Colors.white.withValues(alpha: 0.4),
                labelStyle: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w400,
                ),
                tabs: const [
                  Tab(text: 'Timer'),
                  Tab(text: 'Pomodoro'),
                ],
              ),
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabController,
              children: const [TimerScreen(), PomodoroScreen()],
            ),
          ),
        ],
      ),
    );
  }
}

// Timer Simple Screen
class TimerScreen extends StatefulWidget {
  const TimerScreen({super.key});

  @override
  State<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends State<TimerScreen> {
  int _hours = 0;
  int _minutes = 25;
  int _seconds = 0;

  int _remainingSeconds = 0;
  Timer? _timer;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _dndEnabled = false;
  bool _dndWasEnabled = false;

  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    if (_dndWasEnabled) {
      _disableDND();
    }
    super.dispose();
  }

  Future<void> _playCompletionSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/timer_end.wav'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  Future<void> _toggleDND() async {
    if (_dndEnabled) {
      await _disableDND();
    } else {
      await _enableDND();
    }
  }

  Future<void> _enableDND() async {
    try {
      final status = await Permission.accessNotificationPolicy.status;

      if (!status.isGranted) {
        final result = await Permission.accessNotificationPolicy.request();
        if (!result.isGranted) {
          if (mounted) {
            _showDNDPermissionDialog();
          }
          return;
        }
      }

      const platform = MethodChannel('com.minimalist_timer/dnd');
      final wasEnabled = await platform.invokeMethod('enableDND');

      setState(() {
        _dndEnabled = true;
        _dndWasEnabled = wasEnabled == false;
      });
    } catch (e) {
      debugPrint('Error enabling DND: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Could not enable Do Not Disturb')),
        );
      }
    }
  }

  Future<void> _disableDND() async {
    try {
      const platform = MethodChannel('com.minimalist_timer/dnd');
      await platform.invokeMethod('disableDND');

      setState(() {
        _dndEnabled = false;
        _dndWasEnabled = false;
      });
    } catch (e) {
      debugPrint('Error disabling DND: $e');
    }
  }

  void _showDNDPermissionDialog() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Permission Required'),
        content: const Text(
          'To block notifications, please grant Do Not Disturb access in Settings.',
        ),
        actions: [
          CupertinoDialogAction(
            child: const Text('Cancel'),
            onPressed: () => Navigator.of(context).pop(),
          ),
          CupertinoDialogAction(
            isDefaultAction: true,
            child: const Text('Open Settings'),
            onPressed: () {
              Navigator.of(context).pop();
              openAppSettings();
            },
          ),
        ],
      ),
    );
  }

  void _startTimer() {
    if (_isRunning && !_isPaused) return;

    if (!_isPaused) {
      _remainingSeconds = (_hours * 3600) + (_minutes * 60) + _seconds;
    }

    if (_remainingSeconds == 0) return;

    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _stopTimer();
          _playCompletionSound();
          if (_dndEnabled) {
            _disableDND();
          }
          _showCompletionDialog();
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isPaused = true;
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _remainingSeconds = 0;
    });

    if (_dndEnabled) {
      _disableDND();
    }
  }

  void _showCompletionDialog() {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Time\'s Up!'),
        content: const Text('Your focus session is complete.'),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    int hours = totalSeconds ~/ 3600;
    int minutes = (totalSeconds % 3600) ~/ 60;
    int seconds = totalSeconds % 60;

    if (hours > 0) {
      return '${hours.toString().padLeft(2, '0')}:${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
    }
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isRunning ? _buildRunningTimer() : _buildTimePicker(),
    );
  }

  Widget _buildRunningTimer() {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Center(
            child: GestureDetector(
              onTap: () {
                if (_isPaused) {
                  _startTimer();
                } else {
                  _pauseTimer();
                }
              },
              child: Text(
                _formatTime(_remainingSeconds),
                style: const TextStyle(
                  fontSize: 80,
                  fontWeight: FontWeight.w200,
                  color: Colors.white,
                  letterSpacing: 4,
                ),
              ),
            ),
          ),
          if (_isPaused)
            Positioned(
              left: 0,
              right: 0,
              bottom: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _remainingSeconds =
                            (_hours * 3600) + (_minutes * 60) + _seconds;
                        _isPaused = false;
                      });
                      _startTimer();
                    },
                    child: Container(
                      width: 140,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Restart',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: _stopTimer,
                    child: Container(
                      width: 140,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildTimePicker() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    SizedBox(height: isLandscape ? 10 : 40),
                    Text(
                      'Focus Timer',
                      style: TextStyle(
                        fontSize: isLandscape ? 18 : 24,
                        fontWeight: FontWeight.w300,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    if (!isLandscape) const Spacer(),
                    SizedBox(height: isLandscape ? 10 : 0),
                    SizedBox(
                      height: isLandscape ? 120 : 200,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _buildPicker(
                            value: _hours,
                            maxValue: 23,
                            label: 'hours',
                            onChanged: (value) =>
                                setState(() => _hours = value),
                            isLandscape: isLandscape,
                          ),
                          _buildPicker(
                            value: _minutes,
                            maxValue: 59,
                            label: 'min',
                            onChanged: (value) =>
                                setState(() => _minutes = value),
                            isLandscape: isLandscape,
                          ),
                          _buildPicker(
                            value: _seconds,
                            maxValue: 59,
                            label: 'sec',
                            onChanged: (value) =>
                                setState(() => _seconds = value),
                            isLandscape: isLandscape,
                          ),
                        ],
                      ),
                    ),
                    if (!isLandscape) const Spacer(),
                    SizedBox(height: isLandscape ? 10 : 0),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.do_not_disturb_on_outlined,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: isLandscape ? 16 : 20,
                          ),
                          const SizedBox(width: 12),
                          Text(
                            'Block Notifications',
                            style: TextStyle(
                              color: Colors.white.withValues(alpha: 0.7),
                              fontSize: isLandscape ? 14 : 16,
                              fontWeight: FontWeight.w300,
                            ),
                          ),
                          const SizedBox(width: 12),
                          Transform.scale(
                            scale: isLandscape ? 0.8 : 1.0,
                            child: CupertinoSwitch(
                              value: _dndEnabled,
                              onChanged: (value) => _toggleDND(),
                              activeTrackColor: Colors.white.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isLandscape ? 15 : 40),
                    GestureDetector(
                      onTap: _startTimer,
                      child: Container(
                        width: isLandscape ? 160 : 200,
                        height: isLandscape ? 45 : 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            isLandscape ? 22.5 : 30,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Start',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: isLandscape ? 16 : 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: isLandscape ? 15 : 60),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPicker({
    required int value,
    required int maxValue,
    required String label,
    required ValueChanged<int> onChanged,
    required bool isLandscape,
  }) {
    return SizedBox(
      width: isLandscape ? 80 : 100,
      child: Column(
        children: [
          Expanded(
            child: CupertinoPicker(
              scrollController: FixedExtentScrollController(initialItem: value),
              itemExtent: isLandscape ? 35 : 50,
              onSelectedItemChanged: onChanged,
              selectionOverlay: Container(
                decoration: BoxDecoration(
                  border: Border(
                    top: BorderSide(color: Colors.white.withValues(alpha: 0.2)),
                    bottom: BorderSide(
                      color: Colors.white.withValues(alpha: 0.2),
                    ),
                  ),
                ),
              ),
              children: List.generate(
                maxValue + 1,
                (index) => Center(
                  child: Text(
                    index.toString().padLeft(2, '0'),
                    style: TextStyle(
                      fontSize: isLandscape ? 24 : 32,
                      fontWeight: FontWeight.w300,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ),
          ),
          SizedBox(height: isLandscape ? 4 : 8),
          Text(
            label,
            style: TextStyle(
              fontSize: isLandscape ? 12 : 14,
              color: Colors.white.withValues(alpha: 0.5),
            ),
          ),
        ],
      ),
    );
  }
}

// Pomodoro Screen
class PomodoroScreen extends StatefulWidget {
  const PomodoroScreen({super.key});

  @override
  State<PomodoroScreen> createState() => _PomodoroScreenState();
}

enum PomodoroPhase { work, breakWarning, breakTime }

class _PomodoroScreenState extends State<PomodoroScreen> {
  Timer? _timer;
  bool _isRunning = false;
  bool _isPaused = false;
  bool _dndEnabled = false;

  PomodoroPhase _currentPhase = PomodoroPhase.work;
  int _remainingSeconds = 25 * 60; // 25 minutes
  int _completedPomodoros = 0;

  // Volume control
  int? _savedNotificationVolume;

  final AudioPlayer _audioPlayer = AudioPlayer();

  static const int workDuration = 25 * 60; // 25 minutes
  static const int breakDuration = 5 * 60; // 5 minutes
  static const int warningDuration = 10; // 10 seconds

  @override
  void dispose() {
    _timer?.cancel();
    _audioPlayer.dispose();
    if (_dndEnabled) {
      _restoreNotificationVolume();
    }
    super.dispose();
  }

  Future<void> _playCompletionSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/timer_end.wav'));
    } catch (e) {
      debugPrint('Error playing sound: $e');
    }
  }

  Future<void> _toggleDND() async {
    setState(() {
      _dndEnabled = !_dndEnabled;
    });
  }

  Future<void> _saveAndMuteNotificationVolume() async {
    try {
      const platform = MethodChannel('com.minimalist_timer/volume');
      _savedNotificationVolume = await platform.invokeMethod(
        'getNotificationVolume',
      );
      await platform.invokeMethod('setNotificationVolume', {'volume': 0});
      debugPrint(
        'Saved volume: $_savedNotificationVolume, muted notifications',
      );
    } catch (e) {
      debugPrint('Error managing notification volume: $e');
    }
  }

  Future<void> _restoreNotificationVolume() async {
    if (_savedNotificationVolume != null) {
      try {
        const platform = MethodChannel('com.minimalist_timer/volume');
        await platform.invokeMethod('setNotificationVolume', {
          'volume': _savedNotificationVolume,
        });
        debugPrint('Restored volume to: $_savedNotificationVolume');
        _savedNotificationVolume = null;
      } catch (e) {
        debugPrint('Error restoring notification volume: $e');
      }
    }
  }

  void _startPomodoro() {
    if (_isRunning && !_isPaused) return;

    if (!_isPaused) {
      _remainingSeconds = workDuration;
      _currentPhase = PomodoroPhase.work;
      _completedPomodoros = 0;

      if (_dndEnabled) {
        _saveAndMuteNotificationVolume();
      }
    }

    setState(() {
      _isRunning = true;
      _isPaused = false;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _handlePhaseCompletion();
        }
      });
    });
  }

  void _handlePhaseCompletion() {
    _playCompletionSound();

    switch (_currentPhase) {
      case PomodoroPhase.work:
        _completedPomodoros++;
        _currentPhase = PomodoroPhase.breakWarning;
        _remainingSeconds = warningDuration;
        _showPhaseDialog(
          'Work Session Complete!',
          'Starting break in 10 seconds...',
        );
        break;

      case PomodoroPhase.breakWarning:
        _currentPhase = PomodoroPhase.breakTime;
        _remainingSeconds = breakDuration;
        break;

      case PomodoroPhase.breakTime:
        _currentPhase = PomodoroPhase.work;
        _remainingSeconds = workDuration;
        _showPhaseDialog('Break Complete!', 'Starting work session...');
        break;
    }
  }

  void _pausePomodoro() {
    _timer?.cancel();
    setState(() {
      _isPaused = true;
    });
  }

  void _stopPomodoro() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _isPaused = false;
      _remainingSeconds = workDuration;
      _currentPhase = PomodoroPhase.work;
      _completedPomodoros = 0;
    });

    if (_dndEnabled) {
      _restoreNotificationVolume();
    }
  }

  void _showPhaseDialog(String title, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: Text(title),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('OK'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  String _formatTime(int totalSeconds) {
    int minutes = totalSeconds ~/ 60;
    int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';
  }

  String _getPhaseText() {
    switch (_currentPhase) {
      case PomodoroPhase.work:
        return 'Work Session';
      case PomodoroPhase.breakWarning:
        return 'Break Starting...';
      case PomodoroPhase.breakTime:
        return 'Break Time';
    }
  }

  Color _getPhaseColor() {
    switch (_currentPhase) {
      case PomodoroPhase.work:
        return Colors.red.withValues(alpha: 0.7);
      case PomodoroPhase.breakWarning:
        return Colors.orange.withValues(alpha: 0.7);
      case PomodoroPhase.breakTime:
        return Colors.green.withValues(alpha: 0.7);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: _isRunning ? _buildRunningPomodoro() : _buildPomodoroSetup(),
    );
  }

  Widget _buildRunningPomodoro() {
    return Container(
      color: Colors.black,
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  _getPhaseText(),
                  style: TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.w300,
                    color: _getPhaseColor(),
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 20),
                GestureDetector(
                  onTap: () {
                    if (_isPaused) {
                      _startPomodoro();
                    } else {
                      _pausePomodoro();
                    }
                  },
                  child: Text(
                    _formatTime(_remainingSeconds),
                    style: const TextStyle(
                      fontSize: 80,
                      fontWeight: FontWeight.w200,
                      color: Colors.white,
                      letterSpacing: 4,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'Pomodoros: $_completedPomodoros',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w300,
                    color: Colors.white.withValues(alpha: 0.5),
                  ),
                ),
              ],
            ),
          ),
          if (_isPaused)
            Positioned(
              left: 0,
              right: 0,
              bottom: 100,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  GestureDetector(
                    onTap: () {
                      setState(() {
                        _remainingSeconds = _currentPhase == PomodoroPhase.work
                            ? workDuration
                            : (_currentPhase == PomodoroPhase.breakWarning
                                  ? warningDuration
                                  : breakDuration);
                        _isPaused = false;
                      });
                      _startPomodoro();
                    },
                    child: Container(
                      width: 140,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Restart',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 20),
                  GestureDetector(
                    onTap: _stopPomodoro,
                    child: Container(
                      width: 140,
                      height: 50,
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(25),
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.3),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Text(
                          'Cancel',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.9),
                            fontSize: 16,
                            fontWeight: FontWeight.w300,
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildPomodoroSetup() {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isLandscape = constraints.maxWidth > constraints.maxHeight;

          return SingleChildScrollView(
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: constraints.maxHeight),
              child: IntrinsicHeight(
                child: Column(
                  children: [
                    SizedBox(height: isLandscape ? 20 : 60),
                    Text(
                      'Pomodoro',
                      style: TextStyle(
                        fontSize: isLandscape ? 20 : 28,
                        fontWeight: FontWeight.w300,
                        color: Colors.white.withValues(alpha: 0.7),
                      ),
                    ),
                    SizedBox(height: isLandscape ? 10 : 20),
                    Text(
                      '25 min work • 5 min break',
                      style: TextStyle(
                        fontSize: isLandscape ? 14 : 16,
                        fontWeight: FontWeight.w300,
                        color: Colors.white.withValues(alpha: 0.4),
                      ),
                    ),
                    if (!isLandscape) const Spacer(),
                    SizedBox(height: isLandscape ? 20 : 0),
                    Container(
                      padding: EdgeInsets.all(isLandscape ? 30 : 40),
                      child: Column(
                        children: [
                          _buildInfoRow(
                            Icons.work_outline,
                            'Work Session',
                            '25 minutes',
                            Colors.red.withValues(alpha: 0.7),
                            isLandscape,
                          ),
                          SizedBox(height: isLandscape ? 15 : 20),
                          _buildInfoRow(
                            Icons.coffee_outlined,
                            'Break Time',
                            '5 minutes',
                            Colors.green.withValues(alpha: 0.7),
                            isLandscape,
                          ),
                          SizedBox(height: isLandscape ? 15 : 20),
                          _buildInfoRow(
                            Icons.notifications_outlined,
                            'Warning',
                            '10 seconds before break',
                            Colors.orange.withValues(alpha: 0.7),
                            isLandscape,
                          ),
                        ],
                      ),
                    ),
                    if (!isLandscape) const Spacer(),
                    SizedBox(height: isLandscape ? 10 : 0),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 40),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.volume_off_outlined,
                            color: Colors.white.withValues(alpha: 0.5),
                            size: isLandscape ? 16 : 20,
                          ),
                          const SizedBox(width: 12),
                          Flexible(
                            child: Text(
                              'Mute Notifications',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.7),
                                fontSize: isLandscape ? 14 : 16,
                                fontWeight: FontWeight.w300,
                              ),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Transform.scale(
                            scale: isLandscape ? 0.8 : 1.0,
                            child: CupertinoSwitch(
                              value: _dndEnabled,
                              onChanged: (value) => _toggleDND(),
                              activeTrackColor: Colors.white.withValues(
                                alpha: 0.3,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: isLandscape ? 15 : 40),
                    GestureDetector(
                      onTap: _startPomodoro,
                      child: Container(
                        width: isLandscape ? 160 : 200,
                        height: isLandscape ? 45 : 60,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(
                            isLandscape ? 22.5 : 30,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            'Start Pomodoro',
                            style: TextStyle(
                              color: Colors.black,
                              fontSize: isLandscape ? 16 : 20,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ),
                    ),
                    SizedBox(height: isLandscape ? 20 : 60),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildInfoRow(
    IconData icon,
    String title,
    String subtitle,
    Color color,
    bool isLandscape,
  ) {
    return Row(
      children: [
        Icon(icon, color: color, size: isLandscape ? 20 : 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: isLandscape ? 14 : 16,
                  fontWeight: FontWeight.w400,
                  color: Colors.white.withValues(alpha: 0.9),
                ),
              ),
              Text(
                subtitle,
                style: TextStyle(
                  fontSize: isLandscape ? 12 : 14,
                  fontWeight: FontWeight.w300,
                  color: Colors.white.withValues(alpha: 0.5),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
