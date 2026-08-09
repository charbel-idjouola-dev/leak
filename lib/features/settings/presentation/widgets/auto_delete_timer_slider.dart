import 'package:flutter/material.dart';

class AutoDeleteTimerSlider extends StatelessWidget {
  const AutoDeleteTimerSlider({
    super.key,
    required this.seconds,
    required this.onChanged,
  });

  final int seconds;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Auto-effacement : ${seconds}s'),
        Slider(
          value: seconds.toDouble(),
          min: 30,
          max: 120,
          divisions: 18,
          label: '${seconds}s',
          onChanged: (value) => onChanged(value.round()),
        ),
      ],
    );
  }
}
