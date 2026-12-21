import 'package:flutter/material.dart';

import '../platform/open_link.dart';
import '../portfolio_data.dart';
import 'common.dart';
import 'tokens.dart';

class ProjectsSection extends StatelessWidget {
  const ProjectsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final List<PortfolioProject> projects = PortfolioData.projects;
    return Section(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const SectionTitle(
            title: 'Projects',
            lede:
                'Hackathon builds, internship work and products of my own. Open one for what I did and where to try it.',
          ),
          const SizedBox(height: 40),
          for (final PortfolioProject project in projects)
            ProjectRow(project: project),
          Divider(height: 1, thickness: 1, color: p.line),
          const SizedBox(height: 56),
          Text(
            'Hardware labs',
            style: display(size: 26, weight: 700, width: 90, color: p.ink),
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 40,
            runSpacing: 24,
            children: <Widget>[
              for (final LabProject lab in PortfolioData.labProjects)
                SizedBox(
                  width: 420,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        lab.title,
                        style: body(size: 17, weight: 700, color: p.ink),
                      ),
                      const SizedBox(height: 4),
                      Text(lab.summary, style: body(size: 16, color: p.ink)),
                      Text(lab.detail, style: body(size: 14, color: p.muted)),
                    ],
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class ProjectRow extends StatelessWidget {
  const ProjectRow({required this.project, super.key});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool wide = MediaQuery.sizeOf(context).width >= 900;
    final String meta = <String?>[
      project.context,
      project.team,
      project.year,
    ].whereType<String>().join('\n');

    return Column(
      children: <Widget>[
        Divider(height: 1, thickness: 1, color: p.line),
        Pressable(
          key: Key('project-open-${project.number}'),
          label: 'Open details for ${project.title}. ${project.status}.',
          radius: 4,
          onTap: () => showProjectDetails(context, project),
          child: Builder(
            builder: (BuildContext context) {
              final bool hot = HoverScope.of(context);
              final Widget title = Row(
                children: <Widget>[
                  Flexible(
                    child: Text(
                      project.title,
                      style: display(
                        size: wide ? 34 : 28,
                        weight: 720,
                        width: 88,
                        height: 1.05,
                        color: hot ? p.link : p.ink,
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  AnimatedOpacity(
                    opacity: hot ? 1 : 0,
                    duration: const Duration(milliseconds: 120),
                    child: Icon(Icons.open_in_full_rounded,
                        size: 20, color: p.link),
                  ),
                ],
              );
              final Widget main = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  title,
                  const SizedBox(height: 10),
                  ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Text(
                      project.description,
                      style: body(size: 17, color: p.ink),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    project.stack.join(', '),
                    style: body(size: 14, color: p.muted),
                  ),
                ],
              );
              final Widget side = Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  StatusText(status: project.status),
                  const SizedBox(height: 12),
                  StageStrip(stages: project.stages),
                ],
              );

              return AnimatedContainer(
                duration: const Duration(milliseconds: 140),
                color: hot ? p.surface : Colors.transparent,
                padding: EdgeInsets.symmetric(
                  vertical: wide ? 32 : 26,
                  horizontal: wide ? 16 : 4,
                ),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          SizedBox(
                            width: 230,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Text(
                                meta,
                                style: body(size: 14, color: p.muted),
                              ),
                            ),
                          ),
                          Expanded(child: main),
                          const SizedBox(width: 32),
                          SizedBox(width: 190, child: side),
                        ],
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            meta.replaceAll('\n', ', '),
                            style: body(size: 14, color: p.muted),
                          ),
                          const SizedBox(height: 8),
                          main,
                          const SizedBox(height: 16),
                          side,
                        ],
                      ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class StatusText extends StatelessWidget {
  const StatusText({required this.status, super.key});

  final String status;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final bool live = status.startsWith('Live');
    final bool building = status == 'In development';
    final Color c = live ? p.pass : p.muted;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        Container(
          width: 9,
          height: 9,
          decoration: BoxDecoration(
            color: building ? Colors.transparent : c,
            shape: BoxShape.circle,
            border: Border.all(color: building ? p.running : c, width: 2),
          ),
        ),
        const SizedBox(width: 8),
        Flexible(
          child: Text(status, style: body(size: 15, weight: 650, color: c)),
        ),
      ],
    );
  }
}

class StageStrip extends StatelessWidget {
  const StageStrip({required this.stages, super.key});

  final Set<BuildStage> stages;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final List<String> owned = <String>[
      for (final BuildStage s in BuildStage.values)
        if (stages.contains(s)) s.label.toLowerCase(),
    ];
    return Semantics(
      label: 'Stages I owned: ${owned.join(', ')}',
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              for (final BuildStage s in BuildStage.values)
                Container(
                  width: 30,
                  height: 6,
                  margin: const EdgeInsets.only(right: 4),
                  decoration: BoxDecoration(
                    color: stages.contains(s) ? p.link : p.line,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            owned.isEmpty
                ? ''
                : '${owned.first[0].toUpperCase()}${owned.join(', ').substring(1)}',
            style: body(size: 13, color: p.muted),
          ),
        ],
      ),
    );
  }
}

Future<void> showProjectDetails(BuildContext context, PortfolioProject project) {
  return showDialog<void>(
    context: context,
    barrierLabel: 'Close project details',
    builder: (BuildContext context) => ProjectDialog(project: project),
  );
}

class ProjectDialog extends StatelessWidget {
  const ProjectDialog({required this.project, super.key});

  final PortfolioProject project;

  @override
  Widget build(BuildContext context) {
    final Palette p = context.palette;
    final Size viewport = MediaQuery.sizeOf(context);
    final bool narrow = viewport.width < 640;
    final String meta = <String?>[
      project.context,
      project.team,
      project.year,
    ].whereType<String>().join(', ');

    return Dialog(
      key: const Key('project-preview-dialog'),
      backgroundColor: p.surface,
      surfaceTintColor: Colors.transparent,
      insetPadding: EdgeInsets.all(narrow ? 12 : 32),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 760,
          maxHeight: viewport.height * .9,
        ),
        child: SingleChildScrollView(
          padding: EdgeInsets.all(narrow ? 22 : 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Expanded(
                    child: Semantics(
                      header: true,
                      child: Text(
                        project.title,
                        style: display(
                          size: narrow ? 34 : 46,
                          weight: 760,
                          width: 82,
                          color: p.ink,
                        ),
                      ),
                    ),
                  ),
                  IconButton(
                    tooltip: 'Close project details',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: p.ink),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(meta, style: body(size: 15, color: p.muted)),
              const SizedBox(height: 20),
              Wrap(
                spacing: 28,
                runSpacing: 12,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: <Widget>[
                  StatusText(status: project.status),
                  StageStrip(stages: project.stages),
                ],
              ),
              if (project.imagePath != null) ...<Widget>[
                const SizedBox(height: 24),
                ClipRRect(
                  borderRadius: BorderRadius.circular(6),
                  child: Image.asset(
                    project.imagePath!,
                    semanticLabel: 'Screenshot of ${project.title}',
                    fit: BoxFit.cover,
                  ),
                ),
              ],
              const SizedBox(height: 24),
              Text(project.description, style: body(size: 18, color: p.ink)),
              if (project.points.isNotEmpty) ...<Widget>[
                const SizedBox(height: 20),
                for (final String point in project.points)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Padding(
                          padding: const EdgeInsets.only(top: 10, right: 12),
                          child: Container(width: 8, height: 2, color: p.link),
                        ),
                        Expanded(
                          child: Text(point, style: body(size: 16, color: p.ink)),
                        ),
                      ],
                    ),
                  ),
              ],
              const SizedBox(height: 12),
              Text(
                'Built with ${project.stack.join(', ')}',
                style: body(size: 15, color: p.muted),
              ),
              if (project.note != null) ...<Widget>[
                const SizedBox(height: 16),
                Text(
                  project.note!,
                  key: Key('project-note-${project.number}'),
                  style: body(size: 15, weight: 600, color: p.ink),
                ),
              ],
              if (project.hasLinks) ...<Widget>[
                const SizedBox(height: 28),
                Wrap(
                  spacing: 12,
                  runSpacing: 12,
                  children: <Widget>[
                    if (project.liveUrl != null)
                      ActionButton(
                        key: Key('project-live-${project.number}'),
                        label: project.liveLabel,
                        icon: Icons.open_in_new_rounded,
                        onTap: () => openExternalLink(project.liveUrl!),
                      ),
                    if (project.repoUrl != null)
                      ActionButton(
                        key: Key('project-repo-${project.number}'),
                        label: 'View source',
                        icon: Icons.code_rounded,
                        tone: ButtonTone.outline,
                        onTap: () => openExternalLink(project.repoUrl!),
                      ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
