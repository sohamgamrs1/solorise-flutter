import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/wheel.dart';
import 'home_shell.dart';

/// Four questions, one at a time, in the reference's shape: a progress line, a
/// bold question, and full-width answer cards with a radio circle.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();

  int _step = 0;
  String _avatar = '01';
  String _gender = 'Male';
  int _age = 21;
  String _motivation = 'Health and energy';

  static const _steps = 5;
  static const _genders = ['Male', 'Female', 'Other'];
  static const _motivations = [
    'Health and energy',
    'Peace of mind',
    'Achieving what I set out to do',
    'Freedom and independence',
    'Faith and purpose',
    'People and belonging',
    'Growing as a person',
  ];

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
    await store.saveBody(
      age: _age,
      heightCm: store.heightCm,
      weightKg: store.weightKg,
      experience: store.experience,
      daysPerWeek: store.daysPerWeek,
      focus: store.focus,
    );
    await store.saveAvatar(_avatar);
    await store.saveProfileAnswers(gender: _gender, motivation: _motivation);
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
      backgroundColor: AppColors.panel2,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 18),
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
                      borderRadius: BorderRadius.circular(4),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: (_step + 1) / _steps),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 7,
                          backgroundColor: AppColors.panel3,
                          valueColor: AlwaysStoppedAnimation(AppColors.accent),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 26),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _question(),
                        style: AppType.display.copyWith(fontSize: 28, height: 1.15),
                      ),
                      const SizedBox(height: 22),
                      ..._answers(),
                    ],
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.accent.withValues(alpha: 0.35),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _next,
                  child: Text(
                    'Continue',
                    style: AppType.display.copyWith(
                      fontSize: 15,
                      letterSpacing: 0.6,
                      color: AppColors.ink,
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

  String _question() {
    switch (_step) {
      case 0:
        return 'What do they call you?';
      case 1:
        return 'Pick your face';
      case 2:
        return 'Gender';
      case 3:
        return 'How old are you?';
      default:
        return 'What motivates you?';
    }
  }

  List<Widget> _answers() {
    if (_step == 0) {
      return [
        TextField(
          controller: _name,
          autofocus: true,
          style: AppType.body.copyWith(fontSize: 17),
          decoration: InputDecoration(
            hintText: 'Apex',
            hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
            filled: true,
            fillColor: AppColors.canvas,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.line),
            ),
          ),
        ),
      ];
    }

    if (_step == 1) {
      return [
        GridView.count(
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
        ),
      ];
    }

    if (_step == 3) {
      return [
        Wheel(
          values: List.generate(83, (index) => index + 13),
          value: _age,
          onChanged: (value) => setState(() => _age = value),
          format: (value) => '$value',
          height: 260,
        ),
      ];
    }

    final options = _step == 2 ? _genders : _motivations;
    final chosen = _step == 2 ? _gender : _motivation;

    return options.map((option) {
      final active = option == chosen;
      return GestureDetector(
        onTap: () => setState(() {
          if (_step == 2) {
            _gender = option;
          } else {
            _motivation = option;
          }
        }),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
          decoration: BoxDecoration(
            color: AppColors.canvas,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? AppColors.accent : AppColors.line),
          ),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: active ? AppColors.accent : Colors.transparent,
                  border: Border.all(
                    color: active ? AppColors.accent : AppColors.lineStrong,
                    width: 1.4,
                  ),
                ),
                child: active
                    ? const Icon(Icons.check_rounded, size: 15, color: Colors.white)
                    : null,
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Text(
                  option,
                  style: AppType.display.copyWith(fontSize: 15, height: 1.3),
                ),
              ),
              Icon(Icons.chevron_right_rounded, size: 18, color: AppColors.inkFaint),
            ],
          ),
        ),
      );
    }).toList();
  }
}
