import 'package:ente_components/theme/yolo_style.dart';
import 'package:ente_components/ente_components.dart';
import 'package:flutter/material.dart';

/// The large title every tab starts with.
class TabTitle extends StatelessWidget {
  const TabTitle(this.text, {super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: TextStyles.h1.copyWith(
        fontSize: YoloStyle.instance.material ? 32 : 27,
        height: 1.2,
        letterSpacing: -0.5,
        color: Theme.of(context).colorScheme.onSurface,
      ),
    );
  }
}

/// A tab without a back button; leaves room for the floating bar.
class TabPage extends StatelessWidget {
  const TabPage({
    required this.title,
    required this.children,
    this.action,
    super.key,
  });

  static const _maxWidth = 720.0;

  final String title;
  final Widget? action;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 6, 12, 8),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 50),
              child: Row(
                children: [
                  Expanded(child: TabTitle(title)),
                  ?action,
                ],
              ),
            ),
          ),
          Expanded(
            child: Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: _maxWidth),
                child: ListView(
                  padding: EdgeInsets.fromLTRB(
                    12,
                    0,
                    12,
                    112 + MediaQuery.paddingOf(context).bottom,
                  ),
                  children: children,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
