import 'package:flutter/material.dart';

import '../app_shell.dart';
import '../core/app_tokens.dart';

class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.currentIndex,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.child,
    this.floatingActionButton,
    this.maxWidth = AppLayout.defaultMaxWidth,
    this.contentPadding = AppLayout.pagePadding,
  });

  final int currentIndex;
  final String eyebrow;
  final String title;
  final String subtitle;
  final Widget child;
  final Widget? floatingActionButton;
  final double maxWidth;
  final EdgeInsetsGeometry contentPadding;

  @override
  Widget build(BuildContext context) => AppSliverPage(
        currentIndex: currentIndex,
        eyebrow: eyebrow,
        title: title,
        subtitle: subtitle,
        floatingActionButton: floatingActionButton,
        slivers: [
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: maxWidth),
                child: Padding(padding: contentPadding, child: child),
              ),
            ),
          ),
        ],
      );
}

class AppSliverPage extends StatelessWidget {
  const AppSliverPage({
    super.key,
    required this.currentIndex,
    required this.eyebrow,
    required this.title,
    required this.subtitle,
    required this.slivers,
    this.floatingActionButton,
  });

  final int currentIndex;
  final String eyebrow;
  final String title;
  final String subtitle;
  final List<Widget> slivers;
  final Widget? floatingActionButton;

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: currentIndex,
        floatingActionButton: floatingActionButton,
        child: CustomScrollView(slivers: [
          SliverToBoxAdapter(
            child: PageHeader(
              eyebrow: eyebrow,
              title: title,
              subtitle: subtitle,
            ),
          ),
          ...slivers,
        ]),
      );
}
