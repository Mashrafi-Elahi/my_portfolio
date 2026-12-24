import 'package:flutter/material.dart';

import '../portfolio_data.dart';
import 'agents.dart';
import 'binary_portrait.dart';
import 'common.dart';
import 'sub_page.dart';
import 'tokens.dart';

const String securityRoute = '/security';

class SecurityPage extends StatelessWidget {
  const SecurityPage({required this.onContact, super.key});

  final ValueChanged<BuildContext> onContact;

  @override
  Widget build(BuildContext context) => Theme(
        data: buildTheme(Palette.secure),
        child: Builder(builder: _page),
      );

  Widget _page(BuildContext context) {
    final Palette p = context.palette;
    return SubPage(
      name: 'security',
      children: <Widget>[
        const _SecurityHero(),
        Section(
          child: TwoColumn(
            left: const _Label('Competitions'),
            right: AgentBuilt(
              agent: Agent.redTeam,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final ResultEntry r in PortfolioData.ctfs)
                    _Line(
                      title: r.title,
                      detail: '${r.detail}, ${r.year}',
                    ),
                  const SizedBox(height: 8),
                  const TextLink(
                    key: Key('nsi-team-link'),
                    label: 'See the team on CTFtime',
                    url: PortfolioData.ctfTeamUrl,
                  ),
                ],
              ),
            ),
          ),
        ),
        Section(
          top: 72,
          child: TwoColumn(
            left: const _Label('What I\'m learning next'),
            right: AgentBuilt(
              agent: Agent.tester,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  for (final String goal in PortfolioData.securityGoals)
                    _Line(
                      title: goal.split(': ').first,
                      detail: goal.split(': ').last,
                    ),
                ],
              ),
            ),
          ),
        ),
        const Section(
          top: 72,
          child: TwoColumn(
            left: _Label('OWASP Mobile Top 10, my study list'),
            right: AgentBuilt(
              agent: Agent.planner,
              child: _StudyList(),
            ),
          ),
        ),
        Section(
          top: 72,
          child: TwoColumn(
            left: const _Label('Home lab'),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                if (PortfolioData.securityLabs.isEmpty)
                  Text(
                    'My first lab is next. Each one will be written up here.',
                    style: body(size: 17, color: p.ink),
                  ),
                for (final LabProject lab in PortfolioData.securityLabs)
                  _Line(title: lab.title, detail: lab.summary),
                const SizedBox(height: 8),
                Text(
                  'Tools I use: ${PortfolioData.skills['Security']}',
                  style: body(size: 16, color: p.muted),
                ),
              ],
            ),
          ),
        ),
        Section(
          bottom: 96,
          child: Align(
            alignment: Alignment.centerLeft,
            child: ActionButton(
              key: const Key('security-contact'),
              label: 'Contact me',
              icon: Icons.mail_outline_rounded,
              onTap: () => onContact(context),
            ),
          ),
        ),
      ],
    );
  }
}

class _SecurityHero extends StatelessWidget {
  const _SecurityHero();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final double width = MediaQuery.sizeOf(context).width;
    final bool wide = width >= 980;
    final double gutter = Gutter.of(width);
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Image.asset(
          'assets/images/nsi_team_logo.png',
          width: 72,
          height: 72,
          excludeFromSemantics: true,
          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
        ),
        const SizedBox(height: 24),
        Semantics(
          header: true,
          child: Text(
            'Ex-CTF player, now into mobile security',
            style: display(
              size: wide ? 72 : 44,
              weight: 800,
              width: 78,
              height: .98,
              color: p.blueprintInk,
            ),
          ),
        ),
        const SizedBox(height: 22),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 520),
          child: Text(
            'I played CTFs with ${PortfolioData.ctfTeamName} and other teams. Now I\'m learning to test and break the kind of mobile apps I build.',
            style: body(size: 18, color: p.blueprintMuted),
          ),
        ),
      ],
    );
    return ColoredBox(
      color: p.blueprint,
      child: CustomPaint(
        painter: BinaryFieldPainter(p.code.withValues(alpha: .08)),
        child: Padding(
          padding: EdgeInsets.fromLTRB(gutter, 36, gutter, 0),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: maxContentWidth),
              child: wide
                  ? Row(
                      children: <Widget>[
                        Expanded(flex: 13, child: words),
                        const SizedBox(width: 32),
                        const Expanded(
                          flex: 11,
                          child: PortraitOnArrival(),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        words,
                        const SizedBox(height: 28),
                        Center(
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 380),
                            child: const PortraitOnArrival(),
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _StudyList extends StatelessWidget {
  const _StudyList();

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Wrap(
      spacing: 32,
      runSpacing: 10,
      children: <Widget>[
        for (final (int i, String risk) in PortfolioData.owaspMobile.indexed)
          SizedBox(
            width: 400,
            child: Text.rich(
              TextSpan(
                children: <InlineSpan>[
                  TextSpan(
                    text: 'M${i + 1}  ',
                    style: body(size: 16, weight: 700, color: p.link),
                  ),
                  TextSpan(text: risk, style: body(size: 16, color: p.ink)),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _Label extends StatelessWidget {
  const _Label(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 28),
        child: Semantics(
          header: true,
          child: Text(
            text,
            style: display(
              size: 24,
              weight: 700,
              width: 90,
              height: 1.15,
              color: context.palette.ink,
            ),
          ),
        ),
      );
}

class _Line extends StatelessWidget {
  const _Line({required this.title, required this.detail});

  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text(title, style: body(size: 18, weight: 700, color: p.ink)),
          Text(
            '${detail[0].toUpperCase()}${detail.substring(1)}',
            style: body(size: 16, color: p.muted),
          ),
        ],
      ),
    );
  }
}

class BinaryFieldPainter extends CustomPainter {
  const BinaryFieldPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final List<TextPainter> bits = <TextPainter>[
      for (final String bit in <String>['0', '1'])
        TextPainter(
          text: TextSpan(
            text: bit,
            style: body(size: 13, weight: 600, height: 1, color: color),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    const double step = 32;
    for (int x = 0; x * step < size.width; x++) {
      final int gap = 2 + (x * 7) % 5;
      for (int y = 0; y * step < size.height; y++) {
        if ((y + x * 3) % gap == 0) continue;
        bits[(x * 5 + y * 3 + x * y) % 2]
            .paint(canvas, Offset(x * step + 12, y * step + 10));
      }
    }
    for (final TextPainter bit in bits) {
      bit.dispose();
    }
  }

  @override
  bool shouldRepaint(BinaryFieldPainter old) => old.color != color;
}
