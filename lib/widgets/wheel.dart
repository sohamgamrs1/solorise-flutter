import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// A vertical picker: scroll up and down, the middle line is the answer.
class Wheel extends StatefulWidget {
  const Wheel({
    super.key,
    required this.values,
    required this.value,
    required this.onChanged,
    required this.format,
    this.height = 220,
  });

  final List<int> values;
  final int value;
  final ValueChanged<int> onChanged;
  final String Function(int) format;
  final double height;

  @override
  State<Wheel> createState() => _WheelState();
}

class _WheelState extends State<Wheel> {
  late FixedExtentScrollController _controller;
  static const _itemHeight = 46.0;

  @override
  void initState() {
    super.initState();
    final index = widget.values.indexOf(widget.value);
    _controller = FixedExtentScrollController(initialItem: index < 0 ? 0 : index);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: widget.height,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // the line that marks the answer
          Container(
            height: _itemHeight,
            decoration: BoxDecoration(
              color: AppColors.accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: AppColors.accent.withValues(alpha: 0.35)),
            ),
          ),
          ListWheelScrollView.useDelegate(
            controller: _controller,
            itemExtent: _itemHeight,
            physics: const FixedExtentScrollPhysics(),
            diameterRatio: 1.6,
            perspective: 0.002,
            onSelectedItemChanged: (index) => widget.onChanged(widget.values[index]),
            childDelegate: ListWheelChildBuilderDelegate(
              childCount: widget.values.length,
              builder: (context, index) {
                final value = widget.values[index];
                final selected = value == widget.value;
                return Center(
                  child: Text(
                    widget.format(value),
                    style: AppType.display.copyWith(
                      fontSize: selected ? 26 : 20,
                      color: selected ? AppColors.ink : AppColors.inkFaint,
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
