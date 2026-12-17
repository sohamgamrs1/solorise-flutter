import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/wheel.dart';
import 'home_shell.dart';

/// Eight questions, one at a time. Everything that needs a number uses the
/// vertical wheel: scroll up and down, the middle line is the answer.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();

  int _step = 0;
  String _avatar = '01';
  int _age = 21;
  int _height = 172;
  int _weight = 70;
  String _experience = 'Beginner';
  int _days = 3;
  String _focus = 'Full body';

  static const _steps = 8;
  static const _experiences = ['Never trained', 'Beginner', 'Intermediate', 'Advanced'];
  static const _focuses = ['Full body', 'Upper', 'Lower', 'Core', 'Cardio'];

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step < _steps - 1) {
      setState(() => _step += 1);
      return;
    }
    final store = StoreScope.of(context);
    await store.saveName(_name.text);
    await store.saveAvatar(_avatar);
    await store.saveBody(
      age: _age,
      heightCm: _height,
      weightKg: _weight,
      experience: _experience,
      daysPerWeek: _days,
      focus: _focus,
    );
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: const HomeShell(),
        ),
      ),
      (route) => false,
    );
  }

  void _back() {
    if (_step == 0) {
      Navigator.pop(context);
    } else {
      setState(() => _step -= 1);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.canvas,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  IconButton(
                    onPressed: _back,
                    icon: Icon(Icons.arrow_back_rounded, color: AppColors.ink),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: (_step + 1) / _steps),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 6,
                          backgroundColor: AppColors.panel3,
                          valueColor: AlwaysStoppedAnimation(AppColors.accent),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              Expanded(
                child: AnimatedSwitcher(
                  duration: pageDuration,
                  switchInCurve: pageCurve,
                  transitionBuilder: (child, animation) => FadeTransition(
                    opacity: animation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0, 0.06),
                        end: Offset.zero,
                      ).animate(animation),
                      child: child,
                    ),
                  ),
                  child: SingleChildScrollView(
                    key: ValueKey(_step),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(_title(), style: AppType.display.copyWith(fontSize: 30, height: 1.1)),
                        const SizedBox(height: 18),
                        _body(),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(28)),
                  ),
                  onPressed: _next,
                  child: Text(
                    _step == _steps - 1 ? 'Enter Solorise' : 'Continue',
                    style: AppType.body.copyWith(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: Colors.white,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _title() {
    switch (_step) {
      case 0:
        return 'What do they call you?';
      case 1:
        return 'Pick your face';
      case 2:
        return 'How old are you?';
      case 3:
        return 'How tall are you?';
      case 4:
        return 'What do you weigh?';
      case 5:
        return 'How much have you trained?';
      case 6:
        return 'How many days a week?';
      default:
        return 'What are you training for?';
    }
  }

  Widget _body() {
    switch (_step) {
      case 0:
        return _field(_name, 'Apex', TextInputType.text);
      case 1:
        return _faces();
      case 2:
        return Wheel(
          values: List.generate(83, (index) => index + 13),
          value: _age,
          onChanged: (value) => setState(() => _age = value),
          format: (value) => '$value',
        );
      case 3:
        return Wheel(
          values: List.generate(91, (index) => index + 130),
          value: _height,
          onChanged: (value) => setState(() => _height = value),
          format: (value) => '$value cm',
        );
      case 4:
        return Wheel(
          values: List.generate(121, (index) => index + 35),
          value: _weight,
          onChanged: (value) => setState(() => _weight = value),
          format: (value) => '$value kg',
        );
      case 5:
        return Wheel(
          values: List.generate(_experiences.length, (index) => index),
          value: _experiences.indexOf(_experience),
          onChanged: (value) => setState(() => _experience = _experiences[value]),
          format: (value) => _experiences[value],
        );
      case 6:
        return Wheel(
          values: List.generate(7, (index) => index + 1),
          value: _days,
          onChanged: (value) => setState(() => _days = value),
          format: (value) => '$value days',
        );
      default:
        return Wheel(
          values: List.generate(_focuses.length, (index) => index),
          value: _focuses.indexOf(_focus),
          onChanged: (value) => setState(() => _focus = _focuses[value]),
          format: (value) => _focuses[value],
        );
    }
  }

  Widget _faces() {
    return GridView.count(
      crossAxisCount: 4,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      mainAxisSpacing: 10,
      crossAxisSpacing: 10,
      children: List.generate(12, (index) {
        final id = (index + 1).toString().padLeft(2, '0');
        final active = _avatar == id;
        return GestureDetector(
          onTap: () => setState(() => _avatar = id),
          child: Stack(
            children: [
              Positioned.fill(
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: active ? AppColors.accent : AppColors.line,
                      width: active ? 2.4 : 1,
                    ),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset('assets/avatars/$id.webp', fit: BoxFit.cover),
                ),
              ),
              // the tick, so a chosen face is never in doubt
              if (active)
                Positioned(
                  right: 4,
                  top: 4,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      color: AppColors.accent,
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                    ),
                    child: const Icon(Icons.check_rounded, size: 13, color: Colors.white),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }

  Widget _field(TextEditingController controller, String hint, TextInputType type) {
    return TextField(
      controller: controller,
      autofocus: true,
      keyboardType: type,
      style: AppType.body.copyWith(fontSize: 17),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
        filled: true,
        fillColor: AppColors.panel2,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.line),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.line),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: AppColors.accent, width: 1.6),
        ),
      ),
    );
  }
}
