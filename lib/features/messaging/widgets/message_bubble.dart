import 'package:flutter/material.dart';

class MessageBubble extends StatelessWidget {
  const MessageBubble({super.key, required this.text, required this.isOwn, required this.time});

  final String text;
  final bool isOwn;
  final String time;

  @override
  Widget build(BuildContext context) {
    final align = isOwn ? Alignment.centerRight : Alignment.centerLeft;
    final color = isOwn ? Theme.of(context).colorScheme.primary : Colors.grey.shade200;
    final fg = isOwn ? Colors.white : Colors.black87;
    return Align(
      alignment: align,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: DecoratedBox(
          decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(12)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(text, style: TextStyle(color: fg)),
                const SizedBox(height: 4),
                Text(time, style: TextStyle(color: fg.withOpacity(0.7), fontSize: 11)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
