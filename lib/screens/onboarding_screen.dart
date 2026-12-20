import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import '../widgets/wheel.dart';
import 'home_shell.dart';
import 'legal_screen.dart';

/// Five questions. Each one must be answered before Continue works, and the
/// age step needs both boxes ticked.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();

  int _step = 0;
  String _avatar = '01';
  String _gender = '';
  int _age = 0;
  final _motivation = <String>{};

  bool _olderThan13 = false;
  bool _acceptedTerms = false;
  String? _nameError;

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

  /// Plain letters only, two to twelve of them.
  bool get _nameOk => RegExp(r'^[A-Za-z]{2,12}$').hasMatch(_name.text.trim());

  bool get _canContinue {
    switch (_step) {
      case 0:
        return _nameOk;
      case 1:
        return _avatar.isNotEmpty;
      case 2:
        return _gender.isNotEmpty;
      case 3:
        return _age >= 13 && _olderThan13 && _acceptedTerms;
      default:
        return _motivation.isNotEmpty;
    }
  }

  Future<void> _next() async {
    if (!_canContinue) return;

    if (_step < _steps - 1) {
      setState(() => _step += 1);
      return;
    }

    final store = StoreScope.of(context);
    await store.saveName(_name.text.trim());
    await store.saveAvatar(_avatar);
    await store.saveBody(
      age: _age,
      heightCm: store.heightCm,
      weightKg: store.weightKg,
      experience: store.experience,
      daysPerWeek: store.daysPerWeek,
      focus: store.focus,
    );
    await store.saveProfileAnswers(
      gender: _gender,
      motivation: _motivation.join(', '),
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
              const SizedBox(height: 24),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _question(),
                        style: AppType.display.copyWith(fontSize: 28, height: 1.15),
                      ),
                      const SizedBox(height: 20),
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
                    backgroundColor: _canContinue
                        ? AppColors.accent
                        : AppColors.accent.withValues(alpha: 0.28),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                  onPressed: _canContinue ? _next : null,
                  child: Text(
                    'Continue',
                    style: AppType.display.copyWith(
                      fontSize: 15,
                      letterSpacing: 0.6,
                      color: _canContinue ? Colors.white : AppColors.inkSoft,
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
        return 'What motivates you most?';
    }
  }

  List<Widget> _answers() {
    if (_step == 0) {
      return [
        TextField(
          controller: _name,
          autofocus: true,
          textCapitalization: TextCapitalization.words,
          onChanged: (value) {
            setState(() {
              if (value.trim().isEmpty) {
                _nameError = null;
              } else if (!RegExp(r'^[A-Za-z]{2,12}$').hasMatch(value.trim())) {
                _nameError = 'Letters only, two to twelve of them.';
              } else {
                _nameError = null;
              }
            });
          },
          style: AppType.body.copyWith(fontSize: 17),
          decoration: InputDecoration(
            hintText: 'Apex',
            hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
            filled: true,
            fillColor: AppColors.panel2,
            contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: AppColors.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide(color: _nameError == null ? AppColors.line : AppColors.warn),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Text(
          _nameError ?? 'Plain letters only. No spaces, dots or symbols. 2–12 characters.',
          style: AppType.small.copyWith(
            fontSize: 11,
            color: _nameError == null ? AppColors.inkFaint : AppColors.warn,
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

    if (_step == 2) {
      return _genders.map((option) {
        final active = _gender == option;
        return GestureDetector(
          onTap: () => setState(() => _gender = option),
          child: Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
            decoration: BoxDecoration(
              color: AppColors.panel2,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: active ? AppColors.accent : AppColors.line),
            ),
            child: Row(
              children: [
                _radio(active),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(option, style: AppType.display.copyWith(fontSize: 15, height: 1.3)),
                ),
              ],
            ),
          ),
        );
      }).toList();
    }

    if (_step == 3) {
      return [
        Wheel(
          values: List.generate(83, (index) => index + 13),
          value: _age < 13 ? 21 : _age,
          onChanged: (value) => setState(() => _age = value),
          format: (value) => '$value',
          height: 200,
        ),
        const SizedBox(height: 18),
        _check(
          value: _olderThan13,
          onChanged: (value) => setState(() => _olderThan13 = value),
          child: Text(
            'I am older than 13 years',
            style: AppType.body.copyWith(fontSize: 13.5),
          ),
        ),
        const SizedBox(height: 10),
        _check(
          value: _acceptedTerms,
          onChanged: (value) => setState(() => _acceptedTerms = value),
          child: Wrap(
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('I accept the ', style: AppType.body.copyWith(fontSize: 13.5)),
              GestureDetector(
                onTap: () => _openLegal('terms'),
                child: Text(
                  'Terms of Service',
                  style: AppType.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
              Text(' and ', style: AppType.body.copyWith(fontSize: 13.5)),
              GestureDetector(
                onTap: () => _openLegal('privacy'),
                child: Text(
                  'Privacy Policy',
                  style: AppType.body.copyWith(
                    fontSize: 13.5,
                    fontWeight: FontWeight.w600,
                    color: AppColors.accent,
                    decoration: TextDecoration.underline,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (!_canContinue) ...[
          const SizedBox(height: 10),
          Text(
            'Tick both boxes to continue.',
            style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
          ),
        ],
      ];
    }

    final rows = <Widget>[];
    for (final option in _motivations) {
      final active = _motivation.contains(option);
      rows.add(GestureDetector(
        onTap: () => setState(() {
          if (active) {
            _motivation.remove(option);
          } else if (_motivation.length < 3) {
            _motivation.add(option);
          }
        }),
        child: Container(
          margin: const EdgeInsets.only(bottom: 10),
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
          decoration: BoxDecoration(
            color: AppColors.panel2,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: active ? AppColors.accent : AppColors.line),
          ),
          child: Row(
            children: [
              _radio(active),
              const SizedBox(width: 14),
              Expanded(
                child: Text(option, style: AppType.display.copyWith(fontSize: 14.5, height: 1.3)),
              ),
            ],
          ),
        ),
      ));
    }
    rows.add(
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: Text(
          'Pick up to three. ${_motivation.length}/3 chosen.',
          style: AppType.small.copyWith(fontSize: 11, color: AppColors.inkFaint),
        ),
      ),
    );
    return rows;
  }

  Widget _radio(bool active) {
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: active ? AppColors.accent : Colors.transparent,
        border: Border.all(
          color: active ? AppColors.accent : AppColors.lineStrong,
          width: 1.4,
        ),
      ),
      child: active ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
    );
  }

  Widget _check({
    required bool value,
    required ValueChanged<bool> onChanged,
    required Widget child,
  }) {
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.panel2,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: value ? AppColors.accent : AppColors.line),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6),
                color: value ? AppColors.accent : Colors.transparent,
                border: Border.all(
                  color: value ? AppColors.accent : AppColors.lineStrong,
                  width: 1.4,
                ),
              ),
              child: value ? const Icon(Icons.check_rounded, size: 14, color: Colors.white) : null,
            ),
            const SizedBox(width: 12),
            Expanded(child: child),
          ],
        ),
      ),
    );
  }

  void _openLegal(String kind) {
    Navigator.of(context).push(
      PageRouteBuilder(
        transitionDuration: pageDuration,
        pageBuilder: (_, animation, __) => FadeTransition(
          opacity: animation,
          child: LegalScreen(kind: kind),
        ),
      ),
    );
  }
}
