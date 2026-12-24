import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'agents.dart';
import 'common.dart';
import 'sub_page.dart';
import 'tokens.dart';

const String aboutRoute = '/about';
const String notesRoute = '/notes/';

class AboutPage extends StatelessWidget {
  const AboutPage({
    required this.onContact,
    this.notes = PortfolioData.notes,
    super.key,
  });

  final ValueChanged<BuildContext> onContact;
  final List<Note> notes;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 980;
    final Widget words = AgentBuilt(
      agent: Agent.coder,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          for (final String line in PortfolioData.about)
            Padding(
              padding: const EdgeInsets.only(bottom: 18),
              child: Text(line, style: body(size: 19, color: p.ink)),
            ),
        ],
      ),
    );
    final Widget ambition = AgentBuilt(
      agent: Agent.planner,
      move: AgentMove.deliver,
      child: Panel(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            const GroupTitle('Where I want to go'),
            const SizedBox(height: 12),
            Text(
              PortfolioData.ambition,
              style: body(size: 18, color: p.ink),
            ),
            const SizedBox(height: 22),
            ActionButton(
              key: const Key('about-contact'),
              label: 'Contact me',
              icon: Icons.mail_outline_rounded,
              onTap: () => onContact(context),
            ),
          ],
        ),
      ),
    );
    Widget list(String title, List<String> items) => Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            GroupTitle(title),
            const SizedBox(height: 12),
            for (final String item in items)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text(item, style: body(size: 16, color: p.ink)),
              ),
          ],
        );

    return SubPage(
      name: 'about',
      children: <Widget>[
        Section(
          top: 80,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(title: 'About me'),
              const SizedBox(height: 32),
              if (wide)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Expanded(flex: 7, child: words),
                    const SizedBox(width: 64),
                    Expanded(flex: 5, child: ambition),
                  ],
                )
              else ...<Widget>[words, const SizedBox(height: 16), ambition],
            ],
          ),
        ),
        Section(
          top: 88,
          child: CardGrid(
            gap: 48,
            children: <Widget>[
              list('Education', PortfolioData.education),
              list('Community', PortfolioData.community),
              list('Certifications', PortfolioData.certifications),
            ],
          ),
        ),
        Section(
          bottom: 112,
          child: Column(
            key: const Key('notes'),
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const SectionTitle(
                title: 'Notes',
                lede: 'Blog posts and academic notes.',
              ),
              const SizedBox(height: 32),
              if (notes.isEmpty)
                Text(
                  'Coming soon',
                  style: body(size: 17, weight: 700, color: p.link),
                ),
              for (final Note note in notes)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: _NoteRow(note: note),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

class _NoteRow extends StatelessWidget {
  const _NoteRow({required this.note});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final String? url = note.url;
    return Pressable(
      key: Key('note-${note.slug}'),
      label: url == null ? note.title : '${note.title}, opens in a new tab',
      isLink: true,
      radius: 10,
      onTap: () => url == null
          ? Navigator.of(context).pushNamed('$notesRoute${note.slug}')
          : openExternalLink(url),
      child: Builder(
        builder: (BuildContext context) => Panel(
          child: Row(
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      note.title,
                      style: display(
                        size: 24,
                        weight: 700,
                        width: 90,
                        color: HoverScope.of(context) ? p.link : p.ink,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(note.summary, style: body(size: 16, color: p.muted)),
                    const SizedBox(height: 4),
                    Text(note.date, style: body(size: 14, color: p.muted)),
                  ],
                ),
              ),
              const SizedBox(width: 16),
              Icon(
                url == null
                    ? Icons.article_outlined
                    : Icons.open_in_new_rounded,
                color: p.link,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class NotePage extends StatelessWidget {
  const NotePage({required this.note, super.key});

  final Note note;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    return SubPage(
      name: 'note',
      backLabel: 'All notes',
      onBack: (BuildContext context) {
        final NavigatorState nav = Navigator.of(context);
        nav.canPop() ? nav.pop() : nav.pushReplacementNamed(aboutRoute);
      },
      children: <Widget>[
        Section(
          top: 80,
          bottom: 112,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              SectionTitle(title: note.title, lede: note.date),
              const SizedBox(height: 32),
              for (final String paragraph in note.paragraphs)
                Padding(
                  padding: const EdgeInsets.only(bottom: 18),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 680),
                    child: SelectableText(
                      paragraph,
                      style: body(size: 18, color: p.ink),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
