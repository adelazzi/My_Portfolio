import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_portfolio/app/core/constants/strings_assets_constants.dart';
import 'package:my_portfolio/app/core/design/palette.dart';
import 'package:my_portfolio/app/data/career_data.dart';
import 'package:my_portfolio/app/data/career_repository.dart';
import 'package:my_portfolio/app/modules/mainpage/controllers/mainpage_controller.dart';
import 'package:my_portfolio/app/modules/mainpage/views/shared.dart';

/// "What I've built": every project listed at once, with a live preview beside
/// the list on wide screens. Featured projects come first.
class ProjectsSection extends GetView<MainpageController> {
  const ProjectsSection({super.key});

  static bool _twoPane(BuildContext context) => MediaQuery.sizeOf(context).width >= 900;

  @override
  Widget build(BuildContext context) {
    final repo = CareerRepository.to;
    return SectionFrame(
      top: 120,
      child: Obx(() {
        final all = repo.data.value.projects;
        final lang = repo.lang.value;
        final selectedId = controller.selectedProject.value;
        final twoPane = _twoPane(context);

        // On phones nothing is open after a row is closed (''), except the
        // first project to start with.
        Project? selected;
        for (final p in all) {
          if (p.id == selectedId) selected = p;
        }
        if (selected == null && all.isNotEmpty && (twoPane || selectedId == null)) {
          selected = all.first;
        }

        final index = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            for (final p in all)
              _IndexRow(
                project: p,
                lang: lang,
                selected: p == selected,
                expanded: !twoPane && p == selected,
                selectOnHover: twoPane,
                // Tapping the open row on a phone closes it.
                onSelect: () =>
                    controller.selectedProject.value = !twoPane && p == selected ? '' : p.id,
              ),
            Container(height: 1, color: Palette.of(context).mist),
          ],
        );

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: StringsAssetsConstants.projectsTitle,
              intro: StringsAssetsConstants.projectsIntro,
            ),
            const SizedBox(height: 32),
            if (twoPane)
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 9, child: index),
                  const SizedBox(width: 40),
                  Expanded(
                    flex: 11,
                    child: AnimatedSwitcher(
                      duration: Layout.reduceMotion(context)
                          ? Duration.zero
                          : const Duration(milliseconds: 220),
                      switchInCurve: Curves.easeOut,
                      switchOutCurve: Curves.easeIn,
                      layoutBuilder: (current, previous) => Stack(
                        alignment: AlignmentDirectional.topStart,
                        children: [...previous, if (current != null) current],
                      ),
                      child: selected == null
                          ? const SizedBox.shrink()
                          : _Preview(key: ValueKey(selected.id), project: selected, lang: lang),
                    ),
                  ),
                ],
              )
            else
              index,
          ],
        );
      }),
    );
  }
}

/// One line of the index. On wide screens it drives the preview; on phones it
/// opens in place.
class _IndexRow extends StatefulWidget {
  const _IndexRow({
    required this.project,
    required this.lang,
    required this.selected,
    required this.expanded,
    required this.selectOnHover,
    required this.onSelect,
  });

  final Project project;
  final String lang;
  final bool selected;
  final bool expanded;
  final bool selectOnHover;
  final VoidCallback onSelect;

  @override
  State<_IndexRow> createState() => _IndexRowState();
}

class _IndexRowState extends State<_IndexRow> {
  bool _hover = false;
  bool _focus = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final pr = widget.project;
    final active = widget.selected || _hover;
    final year = '${pr.date.year}';

    return Semantics(
      button: true,
      selected: widget.selected,
      expanded: widget.selectOnHover ? null : widget.expanded,
      label: '${pr.title.of(widget.lang)}, $year',
      child: FocusableActionDetector(
        mouseCursor: SystemMouseCursors.click,
        onShowHoverHighlight: (v) {
          setState(() => _hover = v);
          if (v &&
              widget.selectOnHover &&
              !widget.selected &&
              Get.find<MainpageController>().hoverSelectAllowed) {
            widget.onSelect();
          }
        },
        onShowFocusHighlight: (v) {
          setState(() => _focus = v);
          if (v && widget.selectOnHover && !widget.selected) widget.onSelect();
        },
        actions: {
          ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) {
            widget.onSelect();
            return null;
          }),
        },
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: widget.onSelect,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            decoration: BoxDecoration(
              color: widget.selected ? p.surface : (_hover ? p.surface.withValues(alpha: 0.5) : null),
              border: Border(
                top: BorderSide(color: p.mist),
              ),
            ),
            foregroundDecoration: _focus
                ? BoxDecoration(border: Border.all(color: p.brass, width: 2))
                : null,
            padding: const EdgeInsets.fromLTRB(12, 16, 12, 16),
            child: ExcludeSemantics(
              excluding: !widget.expanded,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      SizedBox(
                        width: 56,
                        child: Text(
                          "'${year.substring(2)}",
                          // Keeps the apostrophe before the digits in Arabic too.
                          textDirection: TextDirection.ltr,
                          textAlign: Directionality.of(context) == TextDirection.rtl
                              ? TextAlign.right
                              : TextAlign.left,
                          style: AppType.h2(context).copyWith(
                            fontSize: 28,
                            height: 1,
                            color: widget.selected ? p.forest : p.muted,
                          ),
                        ),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text.rich(
                              TextSpan(children: [
                                TextSpan(text: pr.title.of(widget.lang)),
                                if (pr.live)
                                  const WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: EdgeInsetsDirectional.only(start: 10),
                                      child: _LiveBadge(),
                                    ),
                                  ),
                                if (pr.award != null)
                                  WidgetSpan(
                                    alignment: PlaceholderAlignment.middle,
                                    child: Padding(
                                      padding: const EdgeInsetsDirectional.only(start: 8),
                                      child: Container(width: 8, height: 8, color: p.brass),
                                    ),
                                  ),
                              ]),
                              style: AppType.label(context).copyWith(
                                fontSize: 17,
                                color: active ? p.forest : p.ink,
                              ),
                            ),
                            if (pr.tech.isNotEmpty) ...[
                              const SizedBox(height: 4),
                              Text(pr.tech.take(4).join('   '), style: AppType.caption(context)),
                            ],
                          ],
                        ),
                      ),
                      if (!widget.selectOnHover)
                        AnimatedRotation(
                          turns: widget.expanded ? 0.5 : 0,
                          duration: Layout.reduceMotion(context)
                              ? Duration.zero
                              : const Duration(milliseconds: 180),
                          child: Icon(Icons.expand_more, color: p.muted),
                        ),
                    ],
                  ),
                  AnimatedSize(
                    duration: Layout.reduceMotion(context)
                        ? Duration.zero
                        : const Duration(milliseconds: 220),
                    curve: Curves.easeOut,
                    alignment: AlignmentDirectional.topStart,
                    child: widget.expanded
                        ? Padding(
                            padding: const EdgeInsets.only(top: 16),
                            child: _ProjectBody(project: pr, lang: widget.lang, showTitle: false),
                          )
                        : const SizedBox(width: double.infinity),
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

/// The large preview beside the index on wide screens.
class _Preview extends StatelessWidget {
  const _Preview({super.key, required this.project, required this.lang});

  final Project project;
  final String lang;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: _ProjectBody(project: project, lang: lang, showTitle: true),
    );
  }
}

/// Image, facts and description of one project.
class _ProjectBody extends StatefulWidget {
  const _ProjectBody({required this.project, required this.lang, required this.showTitle});

  final Project project;
  final String lang;
  final bool showTitle;

  @override
  State<_ProjectBody> createState() => _ProjectBodyState();
}

class _ProjectBodyState extends State<_ProjectBody> {
  bool _expanded = false;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final pr = widget.project;
    final summary = pr.summary.of(widget.lang);
    final long = summary.length > 300 || '\n'.allMatches(summary).length > 3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(4),
          child: AspectRatio(
            aspectRatio: 16 / 10,
            child: Semantics(
              image: true,
              label: pr.title.of(widget.lang),
              child: AssetPicture(pr.image),
            ),
          ),
        ),
        const SizedBox(height: 18),
        Text(
          [pr.date.year.toString(), if (pr.tech.isNotEmpty) pr.tech.join(', ')].join('   '),
          style: AppType.caption(context),
        ),
        if (widget.showTitle) ...[
          const SizedBox(height: 6),
          Text(pr.title.of(widget.lang), style: AppType.h3(context)),
        ],
        if (pr.live) ...[
          const SizedBox(height: 10),
          const _LiveBadge(long: true),
        ],
        if (pr.role != null) ...[
          const SizedBox(height: 10),
          Text.rich(
            TextSpan(children: [
              TextSpan(
                text: '${StringsAssetsConstants.myRole}: ',
                style: AppType.label(context).copyWith(color: p.muted),
              ),
              TextSpan(text: pr.role!.of(widget.lang), style: AppType.label(context)),
            ]),
          ),
        ],
        if (pr.award != null) ...[
          const SizedBox(height: 10),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 6),
                child: Container(width: 8, height: 8, color: p.brass),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(pr.award!.of(widget.lang),
                    style: AppType.label(context).copyWith(color: p.brassText)),
              ),
            ],
          ),
        ],
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: Text(
            summary,
            style: AppType.body(context),
            maxLines: _expanded || !long ? null : 5,
            overflow: _expanded || !long ? TextOverflow.visible : TextOverflow.ellipsis,
          ),
        ),
        if (long) ...[
          const SizedBox(height: 4),
          ReadMoreButton(
            expanded: _expanded,
            lang: widget.lang,
            onTap: () => setState(() => _expanded = !_expanded),
          ),
        ],
        if (pr.links.isNotEmpty) ...[
          SizedBox(height: long ? 8 : 16),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              for (final l in pr.links) ExternalLinkButton(label: l.label.of(widget.lang), url: l.url),
            ],
          ),
        ],
      ],
    );
  }

}

/// Green "Live" mark for products that are in production.
class _LiveBadge extends StatelessWidget {
  const _LiveBadge({this.long = false});

  /// "Live in production" instead of just "Live".
  final bool long;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: p.forest.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(3),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 7,
            height: 7,
            decoration: BoxDecoration(color: p.forest, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(
            long ? StringsAssetsConstants.liveLong : StringsAssetsConstants.live,
            style: AppType.caption(context).copyWith(
              color: p.forest,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
        ],
      ),
    );
  }
}
