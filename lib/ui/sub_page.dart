import 'package:flutter/material.dart';

import '../portfolio_data.dart';
import 'common.dart';
import 'tokens.dart';

void goHome(BuildContext context) {
  final NavigatorState nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.popUntil((Route<dynamic> route) => route.isFirst);
  } else {
    nav.pushReplacementNamed('/');
  }
}

/// A page beside the portfolio, with a header that leads back to it.
class SubPage extends StatelessWidget {
  const SubPage({
    required this.name,
    required this.children,
    this.backLabel = 'Back to portfolio',
    this.onBack,
    super.key,
  });

  final String name;
  final List<Widget> children;
  final String backLabel;
  final ValueChanged<BuildContext>? onBack;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final double width = MediaQuery.sizeOf(context).width;
    return Scaffold(
      key: Key('$name-page'),
      backgroundColor: p.ground,
      body: Column(
        children: <Widget>[
          Container(
            height: 64,
            decoration: BoxDecoration(
              color: p.ground,
              border: Border(bottom: BorderSide(color: p.line)),
            ),
            padding: EdgeInsets.symmetric(horizontal: Gutter.of(width)),
            alignment: Alignment.center,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: <Widget>[
                  Flexible(child: HomeName(onTap: () => goHome(context))),
                  const SizedBox(width: 16),
                  Flexible(
                    child: TextActionButton(
                      key: Key('$name-back'),
                      label: backLabel,
                      icon: Icons.arrow_back_rounded,
                      color: p.link,
                      onTap: () => (onBack ?? goHome)(context),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              key: Key('$name-scroll'),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: children,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HomeName extends StatelessWidget {
  const HomeName({required this.onTap, super.key});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Pressable(
      key: const Key('home-name'),
      label: '${PortfolioData.shortName}, back to the top',
      radius: 4,
      onTap: onTap,
      child: Builder(
        builder: (BuildContext context) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Text(
            PortfolioData.shortName,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: display(
              size: 20,
              weight: 760,
              width: 85,
              color: HoverScope.of(context) ? p.link : p.ink,
            ),
          ),
        ),
      ),
    );
  }
}
