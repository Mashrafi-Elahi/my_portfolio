import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'common.dart';
import 'tokens.dart';

class _TwoColumn extends StatelessWidget {
  const _TwoColumn({required this.left, required this.right});

  final Widget left;
  final Widget right;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.sizeOf(context).width < 900) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[left, const SizedBox(height: 16), right],
      );
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        SizedBox(width: 246, child: left),
        Expanded(child: right),
      ],
    );
  }
}

class ExperienceSection extends StatelessWidget {
  const ExperienceSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(title: 'Experience'),
          const SizedBox(height: 36),
          for (final Experience e in PortfolioData.experience)
            _TwoColumn(
              left: Text(e.period, style: body(size: 15, color: p.muted)),
              right: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Text(
                    e.role,
                    style: display(size: 28, weight: 720, width: 88, color: p.ink),
                  ),
                  Text(e.org, style: body(size: 17, color: p.muted)),
                  const SizedBox(height: 16),
                  for (final String point in e.points)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 680),
                        child: Text(point, style: body(size: 17, color: p.ink)),
                      ),
                    ),
                ],
              ),
            ),
          const SizedBox(height: 40),
          _TwoColumn(
            left: Text('Skills', style: body(size: 15, color: p.muted)),
            right: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                for (final MapEntry<String, String> s
                    in PortfolioData.skills.entries)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text.rich(
                      TextSpan(
                        children: <InlineSpan>[
                          TextSpan(
                            text: '${s.key}  ',
                            style: body(size: 16, weight: 700, color: p.ink),
                          ),
                          TextSpan(
                            text: s.value,
                            style: body(size: 16, color: p.ink),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class ResultsSection extends StatelessWidget {
  const ResultsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Competitions and results',
            lede: 'CTFs, hackathons and challenges, newest first.',
          ),
          const SizedBox(height: 36),
          for (final ResultEntry r in PortfolioData.results)
            Padding(
              padding: const EdgeInsets.only(bottom: 22),
              child: _TwoColumn(
                left: Text(r.year, style: body(size: 15, color: p.muted)),
                right: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(r.title, style: body(size: 18, weight: 700, color: p.ink)),
                    Text(r.detail, style: body(size: 16, color: p.ink)),
                  ],
                ),
              ),
            ),
          _TwoColumn(
            left: const SizedBox.shrink(),
            right: Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              children: <Widget>[
                Text(
                  'I also practise CTFs with ',
                  style: body(size: 16, color: p.muted),
                ),
                const TextLink(
                  key: Key('nsi-team-link'),
                  label: PortfolioData.ctfTeamName,
                  url: PortfolioData.ctfTeamUrl,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    Widget group(String title, List<String> items) {
      return SizedBox(
        width: 340,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              title,
              style: display(size: 22, weight: 700, width: 90, color: p.ink),
            ),
            const SizedBox(height: 10),
            for (final String item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Text(item, style: body(size: 16, color: p.ink)),
              ),
          ],
        ),
      );
    }

    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(title: 'Education and community'),
          const SizedBox(height: 32),
          Wrap(
            spacing: 48,
            runSpacing: 32,
            children: <Widget>[
              group('Education', PortfolioData.education),
              group('Community', PortfolioData.community),
              group('Certifications', PortfolioData.certifications),
            ],
          ),
        ],
      ),
    );
  }
}

class ContactSection extends StatelessWidget {
  const ContactSection({required this.onMessage, super.key});

  final VoidCallback onMessage;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 800;
    return Section(
      bottom: 64,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Semantics(
            header: true,
            child: Text(
              'Have something to build?',
              style: display(
                size: wide ? 84 : 46,
                weight: 800,
                width: 75,
                height: .95,
                color: p.ink,
              ),
            ),
          ),
          const SizedBox(height: 18),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 600),
            child: Text(
              'Internships, freelance work or a hackathon team. A message here goes straight to my inbox.',
              style: body(size: 18, color: p.muted),
            ),
          ),
          const SizedBox(height: 30),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: <Widget>[
              ActionButton(
                key: const Key('mail-me-button'),
                label: 'Send a message',
                icon: Icons.mail_outline_rounded,
                onTap: onMessage,
              ),
              ActionButton(
                label: 'LinkedIn',
                tone: ButtonTone.outline,
                onTap: () => openExternalLink(PortfolioData.linkedInUrl),
              ),
              ActionButton(
                label: 'GitHub',
                tone: ButtonTone.outline,
                onTap: () => openExternalLink(PortfolioData.githubUrl),
              ),
              ActionButton(
                key: const Key('contact-cv-button'),
                label: 'Download CV',
                tone: ButtonTone.outline,
                onTap: () => openExternalLink(PortfolioData.cvUrl),
              ),
            ],
          ),
          const SizedBox(height: 96),
          Divider(height: 1, thickness: 1, color: p.line),
          const SizedBox(height: 20),
          Wrap(
            key: const Key('portfolio-footer'),
            spacing: 24,
            runSpacing: 8,
            children: <Widget>[
              Text('© 2026 ${PortfolioData.shortName}',
                  style: body(size: 14, color: p.muted)),
              Text(
                '${PortfolioData.location}, ${PortfolioData.timezone}',
                style: body(size: 14, color: p.muted),
              ),
              Text(
                'Built in Flutter, LLM-assisted',
                style: body(size: 14, color: p.muted),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
