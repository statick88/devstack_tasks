// lib/presentation/pages/pomodoro_timer_page.dart
import 'dart:async';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:audioplayers/audioplayers.dart';

import 'package:devstack_tasks/injection_container.dart';
import 'package:devstack_tasks/domain/entities/pomodoro_session.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_bloc.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_event.dart';
import 'package:devstack_tasks/presentation/blocs/pomodoro/pomodoro_state.dart';
import 'package:devstack_tasks/presentation/common/theme/app_colors.dart';

class PomodoroTimerPage extends StatefulWidget {
  const PomodoroTimerPage({super.key});

  @override
  State<PomodoroTimerPage> createState() => _PomodoroTimerPageState();
}

class _PomodoroTimerPageState extends State<PomodoroTimerPage>
    with SingleTickerProviderStateMixin {
  Timer? _timer;
  late AnimationController _animationController;
  final AudioPlayer _audioPlayer = AudioPlayer();

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      duration: const Duration(minutes: 25),
      vsync: this,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    _audioPlayer.dispose();
    super.dispose();
  }

  void _playStartSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/start.wav'));
    } catch (_) {}
  }

  void _playCompleteSound() async {
    try {
      await _audioPlayer.play(AssetSource('sounds/complete.wav'));
    } catch (_) {}
  }

  void _startTimer(PomodoroBloc bloc, Duration duration) {
    _animationController.duration = duration;
    _animationController.reset();
    _animationController.forward();

    _timer?.cancel();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      bloc.add(const PomodoroTick(elapsed: Duration(seconds: 1)));
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
    _animationController.stop();
  }

  @override
  Widget build(BuildContext context) {
    final phase = context.select<PomodoroBloc, PomodoroPhase>(
      (bloc) => bloc.state.activeSession?.currentPhase ?? PomodoroPhase.focus,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Focus Timer'),
        backgroundColor: _getPhaseBackgroundColor(phase),
        elevation: 0,
      ),
      body: SafeArea(
        child: BlocProvider(
          create: (_) => sl<PomodoroBloc>(),
          child: BlocConsumer<PomodoroBloc, PomodoroState>(
            listener: (context, state) {
              if (state.error != null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.error!),
                    backgroundColor: AppColors.error,
                  ),
                );
              }
              if (state.successMessage != null && state.activeSession == null) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(state.successMessage!),
                    backgroundColor: AppColors.success,
                  ),
                );
                _playCompleteSound();
              }
              if (state.activeSession?.status == PomodoroStatus.running) {
                final prevState = context.read<PomodoroBloc>().state;
                if (prevState.activeSession?.status != PomodoroStatus.running) {
                  _playStartSound();
                }
              }
            },
            builder: (context, state) {
              return _buildContent(context, state, phase);
            },
          ),
        ),
      ),
    );
  }

  Color _getPhaseBackgroundColor(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.focus:
        return AppColors.pomodoroBackgroundFocus;
      case PomodoroPhase.shortBreak:
        return AppColors.pomodoroBackgroundShortBreak;
      case PomodoroPhase.longBreak:
        return AppColors.pomodoroBackgroundLongBreak;
    }
  }

  Widget _buildContent(
      BuildContext context, PomodoroState state, PomodoroPhase phase) {
    final bloc = context.read<PomodoroBloc>();
    final session = state.activeSession;
    final phaseColor = _getPhaseColor(phase);
    final backgroundColor = _getPhaseBackgroundColor(phase);

    if (session != null &&
        _timer == null &&
        session.status == PomodoroStatus.running) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _startTimer(bloc, session.remainingTime);
      });
    }

    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [
            backgroundColor,
            AppColors.background,
          ],
          stops: const [0.3, 1.0],
        ),
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final availableHeight = constraints.maxHeight;
          final isCompact = availableHeight < 600;

          return SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _buildPhaseHeader(phase, phaseColor),
                  SizedBox(height: isCompact ? 16 : 24),
                  _buildTimerDisplay(session, phase, phaseColor),
                  SizedBox(height: isCompact ? 16 : 24),
                  _buildControls(session, bloc, phase),
                  SizedBox(height: isCompact ? 12 : 16),
                  _buildProgressSection(state, phaseColor),
                  SizedBox(height: isCompact ? 12 : 16),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildPhaseHeader(PomodoroPhase phase, Color phaseColor) {
    final phaseNames = {
      PomodoroPhase.focus: 'Focus Time',
      PomodoroPhase.shortBreak: 'Short Break',
      PomodoroPhase.longBreak: 'Long Break',
    };

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: phaseColor.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        phaseNames[phase]!,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFF4CAF50), // Verde para letras
          fontSize: 20,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }

  Widget _buildTimerDisplay(
      PomodoroSession? session, PomodoroPhase phase, Color phaseColor) {
    final duration = session?.remainingTime ?? const Duration(minutes: 25);
    final minutes = duration.inMinutes.remainder(60);
    final seconds = duration.inSeconds.remainder(60);
    final timeString =
        '${minutes.toString().padLeft(2, '0')}:${seconds.toString().padLeft(2, '0')}';

    double progress = 0.0;
    if (session != null) {
      final totalDuration = session.currentPhase == PomodoroPhase.focus
          ? PomodoroSession.focusDurationMinutes * 60
          : session.currentPhase == PomodoroPhase.shortBreak
              ? PomodoroSession.shortBreakMinutes * 60
              : PomodoroSession.longBreakMinutes * 60;
      final elapsed = totalDuration - session.remainingTime.inSeconds;
      progress = elapsed / totalDuration;
    }

    return Column(
      children: [
        SizedBox(
          width: 280,
          height: 280,
          child: Stack(
            fit: StackFit.expand,
            children: [
              CircularProgressIndicator(
                value: 1 - progress,
                strokeWidth: 12,
                backgroundColor: phaseColor.withValues(alpha: 0.2),
                valueColor: AlwaysStoppedAnimation<Color>(phaseColor),
              ),
              Center(
                child: Text(
                  timeString,
                  style: const TextStyle(
                    fontSize: 72,
                    fontWeight: FontWeight.w700,
                    color: Color(0xFF4CAF50), // Verde para letras
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        if (session != null && session.completedFocusSessions > 0)
          Text(
            session.completedFocusSessions == 1
                ? '1st Focus Session'
                : '${session.completedFocusSessions}th Focus Session',
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.w600,
              color: Color(0xFF4CAF50), // Verde para letras
            ),
          ),
      ],
    );
  }

  Widget _buildControls(
      PomodoroSession? session, PomodoroBloc bloc, PomodoroPhase phase) {
    final phaseColor = _getPhaseColor(phase);

    if (session == null) {
      return ElevatedButton.icon(
        onPressed: () {
          _startTimer(bloc, const Duration(minutes: 25));
          bloc.add(const PomodoroStart());
        },
        icon: const Icon(Icons.play_arrow, size: 28),
        label: const Text(
          'Start Focus Session',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600),
        ),
        style: ElevatedButton.styleFrom(
          padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 20),
          backgroundColor: phaseColor,
          foregroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      );
    }

    if (session.status == PomodoroStatus.running) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildControlButton(
            icon: Icons.pause,
            label: 'Pause',
            color: AppColors.warning,
            onPressed: () {
              _stopTimer();
              bloc.add(const PomodoroPause());
            },
          ),
          const SizedBox(width: 24),
          _buildControlButton(
            icon: Icons.stop,
            label: 'Stop',
            color: AppColors.error,
            onPressed: () {
              _stopTimer();
              bloc.add(const PomodoroStop());
            },
          ),
          if (session.currentPhase != PomodoroPhase.focus) ...[
            const SizedBox(width: 24),
            _buildControlButton(
              icon: Icons.skip_next,
              label: 'Skip',
              color: AppColors.info,
              onPressed: () => bloc.add(const PomodoroSkipBreak()),
            ),
          ],
        ],
      );
    }

    if (session.status == PomodoroStatus.paused) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          _buildControlButton(
            icon: Icons.play_arrow,
            label: 'Resume',
            color: AppColors.success,
            onPressed: () {
              bloc.add(const PomodoroResume());
              _startTimer(bloc, session.remainingTime);
            },
          ),
          const SizedBox(width: 24),
          _buildControlButton(
            icon: Icons.stop,
            label: 'Stop',
            color: AppColors.error,
            onPressed: () {
              _stopTimer();
              bloc.add(const PomodoroStop());
            },
          ),
        ],
      );
    }

    return const SizedBox.shrink();
  }

  Widget _buildControlButton({
    required IconData icon,
    required String label,
    required Color color,
    required VoidCallback onPressed,
  }) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: Icon(icon, color: color),
      label: Text(
        label,
        style: TextStyle(color: color, fontWeight: FontWeight.w600),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color.withValues(alpha: 0.1),
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: color, width: 2),
        ),
      ),
    );
  }

  Widget _buildProgressSection(PomodoroState state, Color phaseColor) {
    final theme = Theme.of(context);
    final session = state.activeSession;
    final completedFocusSessions = session?.completedFocusSessions ?? 0;
    const totalFocusSessions = 4;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface.withValues(alpha: 0.8),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: theme.colorScheme.outline.withValues(alpha: 0.2),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            'Session Progress',
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.w600,
              color: const Color(0xFF4CAF50), // Verde para letras
            ),
          ),
          const SizedBox(height: 12),
          // Focus sessions row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Focus:',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF4CAF50), // Verde para letras
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              ...List.generate(4, (index) {
                final isCompleted =
                    index < (completedFocusSessions % totalFocusSessions);
                final isCurrent =
                    index == (completedFocusSessions % totalFocusSessions);

                return Container(
                  width: 20,
                  height: 20,
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  decoration: BoxDecoration(
                    color: isCompleted
                        ? AppColors.success
                        : isCurrent
                            ? phaseColor
                            : theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(4),
                    border: Border.all(
                      color: isCompleted || isCurrent
                          ? Colors.transparent
                          : theme.colorScheme.outline.withValues(alpha: 0.3),
                      width: 1,
                    ),
                  ),
                  child: Icon(
                    isCompleted ? Icons.check : Icons.timer,
                    color: isCompleted || isCurrent
                        ? Colors.white
                        : theme.colorScheme.onSurfaceVariant,
                    size: 14,
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),
          // Short breaks row
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Breaks:',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF4CAF50), // Verde para letras
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              ...List.generate(3, (index) {
                final isCompletedBreak = completedFocusSessions > index &&
                    (completedFocusSessions - 1) / totalFocusSessions >
                        index / 3;
                final isCurrentBreak = completedFocusSessions > 0 &&
                    (completedFocusSessions - 1) / totalFocusSessions ==
                        index / 3 &&
                    (completedFocusSessions % totalFocusSessions) != 0;

                return GestureDetector(
                  onTap: () {
                    final bloc = context.read<PomodoroBloc>();
                    if (session?.currentPhase == PomodoroPhase.shortBreak) {
                      bloc.add(const PomodoroSwitchBreak(toLongBreak: true));
                    } else if (session?.currentPhase ==
                        PomodoroPhase.longBreak) {
                      bloc.add(const PomodoroSwitchBreak(toLongBreak: false));
                    }
                  },
                  child: Container(
                    width: 16,
                    height: 16,
                    margin: const EdgeInsets.symmetric(horizontal: 1),
                    decoration: BoxDecoration(
                      color: isCompletedBreak
                          ? AppColors.pomodoroShortBreak
                          : isCurrentBreak
                              ? AppColors.pomodoroShortBreak
                                  .withValues(alpha: 0.7)
                              : theme.colorScheme.surfaceContainerHighest,
                      borderRadius: BorderRadius.circular(3),
                      border: Border.all(
                        color: isCompletedBreak || isCurrentBreak
                            ? AppColors.pomodoroShortBreak
                            : theme.colorScheme.outline.withValues(alpha: 0.3),
                        width: isCurrentBreak ? 2 : 1,
                      ),
                    ),
                    child: Icon(
                      Icons.coffee,
                      color: isCompletedBreak || isCurrentBreak
                          ? Colors.white
                          : theme.colorScheme.onSurfaceVariant,
                      size: 10,
                    ),
                  ),
                );
              }),
            ],
          ),
          const SizedBox(height: 8),
          // Long break
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Long Break:',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: const Color(0xFF4CAF50), // Verde para letras
                  fontWeight: FontWeight.w500,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                width: 16,
                height: 16,
                decoration: BoxDecoration(
                  color: completedFocusSessions >= totalFocusSessions
                      ? AppColors.pomodoroLongBreak
                      : theme.colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(3),
                  border: Border.all(
                    color: completedFocusSessions >= totalFocusSessions
                        ? Colors.transparent
                        : theme.colorScheme.outline.withValues(alpha: 0.3),
                    width: 1,
                  ),
                ),
                child: Icon(
                  Icons.bedtime,
                  color: completedFocusSessions >= totalFocusSessions
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                  size: 10,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Color _getPhaseColor(PomodoroPhase phase) {
    switch (phase) {
      case PomodoroPhase.focus:
        return AppColors.pomodoroFocus;
      case PomodoroPhase.shortBreak:
        return AppColors.pomodoroShortBreak;
      case PomodoroPhase.longBreak:
        return AppColors.pomodoroLongBreak;
    }
  }
}
