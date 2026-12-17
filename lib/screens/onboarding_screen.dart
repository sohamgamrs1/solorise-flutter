import 'package:flutter/material.dart';

import '../data/store.dart';
import '../theme/app_theme.dart';
import 'home_shell.dart';

/// Three questions, one at a time, with a bar that fills as you go.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _name = TextEditingController();
  final _age = TextEditingController();
  final _weight = TextEditingController();
  int _step = 0;
  String _avatar = '01';

  @override
  void dispose() {
    _name.dispose();
    _age.dispose();
    _weight.dispose();
    super.dispose();
  }

  Future<void> _next() async {
    if (_step < 3) {
      setState(() => _step += 1);
      return;
    }
    final store = StoreScope.of(context);
    await store.saveName(_name.text);
    await store.saveAvatar(_avatar);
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

  @override
  Widget build(BuildContext context) {
    final titles = ['What do they call you?', 'Pick your face', 'How old are you?', 'What do you weigh?'];
    final hints = ['Apex', '', '24', '72'];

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
                    onPressed: () => _step == 0 ? Navigator.pop(context) : setState(() => _step -= 1),
                    icon: const Icon(Icons.arrow_back_rounded, color: AppColors.ink),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: 0, end: (_step + 1) / 4),
                        duration: const Duration(milliseconds: 420),
                        curve: Curves.easeOutCubic,
                        builder: (context, value, _) => LinearProgressIndicator(
                          value: value,
                          minHeight: 6,
                          backgroundColor: AppColors.panel3,
                          valueColor: const AlwaysStoppedAnimation(AppColors.accent),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Spacer(),
              AnimatedSwitcher(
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
                child: Column(
                  key: ValueKey(_step),
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      titles[_step],
                      style: AppType.display.copyWith(fontSize: 30, height: 1.1),
                    ),
                    const SizedBox(height: 18),
                    if (_step == 1)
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
                            child: Container(
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: active ? AppColors.accent : AppColors.line,
                                  width: active ? 2 : 1,
                                ),
                              ),
                              clipBehavior: Clip.antiAlias,
                              child: Image.asset('assets/avatars/$id.webp', fit: BoxFit.cover),
                            ),
                          );
                        }),
                      )
                    else
                      TextField(
                        controller: _step == 0 ? _name : (_step == 2 ? _age : _weight),
                        autofocus: true,
                        keyboardType: _step == 0 ? TextInputType.text : TextInputType.number,
                        style: AppType.body.copyWith(fontSize: 17),
                        decoration: InputDecoration(
                          hintText: hints[_step],
                          hintStyle: AppType.body.copyWith(color: AppColors.inkFaint),
                          filled: true,
                          fillColor: AppColors.panel2,
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.line),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: const BorderSide(color: AppColors.accent, width: 1.6),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const Spacer(),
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
                    _step == 3 ? 'Enter Solorise' : 'Continue',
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
}
