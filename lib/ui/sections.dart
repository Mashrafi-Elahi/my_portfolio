import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'agents.dart';
import 'common.dart';
import 'tokens.dart';

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({required this.onSecurity, super.key});

  final VoidCallback onSecurity;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 980;
    final Widget work = AgentBuilt(
      agent: Agent.coder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final Experience e in PortfolioData.experience) ...<Widget>[
            GroupTitle(e.role),
            Text(
              '${e.org}, ${e.period}',
              style: body(size: 16, color: p.muted),
            ),
            const SizedBox(height: 16),
            for (final String point in e.points)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(point, style: body(size: 17, color: p.ink)),
              ),
          ],
        ],
      ),
    );
    final Widget skills = AgentBuilt(
      agent: Agent.planner,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const GroupTitle('Skills'),
          const SizedBox(height: 16),
          for (final MapEntry<String, String> s in PortfolioData.skills.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  SizedBox(
                    width: 104,
                    child: Text(
                      s.key,
                      style: body(size: 16, weight: 700, color: p.ink),
                    ),
                  ),
                  Expanded(
                    child: Text(s.value, style: body(size: 16, color: p.ink)),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(title: 'Experience'),
          const SizedBox(height: 36),
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Expanded(child: work),
                const SizedBox(width: 64),
                Expanded(child: skills),
              ],
            )
          else ...<Widget>[work, const SizedBox(height: 32), skills],
          const SizedBox(height: 40),
          AgentBuilt(
            agent: Agent.redTeam,
            move: AgentMove.deliver,
            child: SecurityCard(onOpen: onSecurity),
          ),
        ],
      ),
    );
  }
}

class SecurityCard extends StatelessWidget {
  const SecurityCard({required this.onOpen, super.key});

  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: p.surface,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: p.line),
      ),
      child: Wrap(
        spacing: 24,
        runSpacing: 20,
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Image.asset(
                'assets/images/nsi_team_logo.png',
                width: 56,
                height: 56,
                excludeFromSemantics: true,
                errorBuilder: (_, __, ___) => const SizedBox.shrink(),
              ),
              const SizedBox(width: 16),
              Flexible(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Ex-CTF player',
                      style: display(
                        size: 28,
                        weight: 720,
                        width: 88,
                        height: 1.05,
                        color: p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      PortfolioData.ctfTeamName,
                      style: body(size: 16, color: p.muted),
                    ),
                  ],
                ),
              ),
            ],
          ),
          ActionButton(
            key: const Key('open-security'),
            label: 'See my security side',
            icon: Icons.terminal_rounded,
            onTap: onOpen,
          ),
        ],
      ),
    );
  }
}

class ResultsSection extends StatefulWidget {
  const ResultsSection({super.key});

  @override
  State<ResultsSection> createState() => _ResultsSectionState();
}

class _ResultsSectionState extends State<ResultsSection> {
  static const int _shown = 3;
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    const List<ResultEntry> all = PortfolioData.results;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Hackathons',
            lede: 'I\'m a regular at hackathons and competitions.',
          ),
          const SizedBox(height: 32),
          CardGrid(
            children: <Widget>[
              for (final (int i, ResultEntry r)
                  in all.take(_open ? all.length : _shown).indexed)
                AgentBuilt(
                  key: ValueKey<String>(r.title),
                  agent: Agent.values[i % Agent.values.length],
                  move: AgentMove.deliver,
                  delay: Duration(milliseconds: 180 * (i % 3)),
                  child: Panel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(r.year, style: body(size: 14, color: p.muted)),
                        const SizedBox(height: 6),
                        Text(
                          r.title,
                          style: body(size: 18, weight: 700, color: p.ink),
                        ),
                        const SizedBox(height: 4),
                        Text(r.detail, style: body(size: 16, color: p.ink)),
                      ],
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          Align(
            alignment: Alignment.centerRight,
            child: MoreToggle(
              key: const Key('more-results'),
              open: _open,
              hidden: all.length - _shown,
              onTap: () => setState(() => _open = !_open),
            ),
          ),
        ],
      ),
    );
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({
    required this.onMessage,
    super.key,
  });

  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 980;
    final Widget words = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Semantics(
          header: true,
          child: Text(
            'Have something to build?',
            style: display(
              size: wide ? 76 : 46,
              weight: 800,
              width: 75,
              height: .95,
              color: p.ink,
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          '${PortfolioData.lookingFor} Freelance work and hackathon teams are welcome too.',
          style: body(size: 18, color: p.muted),
        ),
      ],
    );
    final Widget actions = Wrap(
      spacing: 12,
      runSpacing: 12,
      alignment: wide ? WrapAlignment.end : WrapAlignment.start,
      children: <Widget>[
        ActionButton(
          key: const Key('mail-me-button'),
          label: 'Contact me',
          icon: Icons.mail_outline_rounded,
          onTap: onMessage,
        ),
        ActionButton(
          key: const Key('contact-cv-button'),
          label: 'Download CV',
          icon: Icons.description_outlined,
          tone: ButtonTone.outline,
          onTap: () => openExternalLink(PortfolioData.cvUrl),
        ),
        const BrandLink.gitHub(),
        const BrandLink.linkedIn(),
      ],
    );
    return Section(
      bottom: 40,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (wide)
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: <Widget>[
                Expanded(flex: 7, child: words),
                const SizedBox(width: 48),
                Expanded(flex: 5, child: actions),
              ],
            )
          else ...<Widget>[words, const SizedBox(height: 28), actions],
          const SizedBox(height: 96),
          Divider(height: 1, thickness: 1, color: p.line),
          const SizedBox(height: 20),
          SizedBox(
            key: const Key('portfolio-footer'),
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 24,
              runSpacing: 8,
              children: <Widget>[
                Text(
                  '© 2026 ${PortfolioData.shortName}, ${PortfolioData.location}',
                  style: body(size: 14, color: p.muted),
                ),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      'Built with Flutter',
                      style: body(size: 14, color: p.muted),
                    ),
                    const SizedBox(width: 6),
                    const ExcludeSemantics(child: FlutterLogo(size: 16)),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
