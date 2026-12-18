import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_portfolio/app/core/constants/strings_assets_constants.dart';
import 'package:my_portfolio/app/core/design/palette.dart';
import 'package:my_portfolio/app/data/career_data.dart';
import 'package:my_portfolio/app/data/career_repository.dart';
import 'package:my_portfolio/app/modules/mainpage/views/shared.dart';

/// Skills grouped by area, in the order the areas first appear in career.json.
/// Daily tools are in bold, the others in regular text.
class SkillsSection extends StatelessWidget {
  const SkillsSection({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CareerRepository.to;
    return SectionFrame(
      top: 120,
      child: Obx(() {
        final data = repo.data.value;
        final lang = repo.lang.value;

        // Grouped by the English area name; shown in the visitor's language.
        final areas = <String, List<Skill>>{};
        final areaTitles = <String, String>{};
        for (final s in data.skills) {
          final key = s.area.of('en');
          areas.putIfAbsent(key, () => []).add(s);
          areaTitles[key] = s.area.of(lang).isEmpty ? '—' : s.area.of(lang);
        }
        for (final list in areas.values) {
          list.sort((a, b) => a.level.index.compareTo(b.level.index));
        }

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: StringsAssetsConstants.skillsTitle,
              intro: StringsAssetsConstants.skillsHint,
            ),
            const SizedBox(height: 36),
            LayoutBuilder(builder: (context, c) {
              const gap = 40.0;
              final columns = c.maxWidth >= 1000 ? 3 : (c.maxWidth >= 560 ? 2 : 1);
              final width = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: 40,
                children: [
                  for (final area in areas.entries)
                    SizedBox(
                      width: width,
                      child: _AreaColumn(
                        title: areaTitles[area.key]!,
                        skills: area.value,
                        lang: lang,
                      ),
                    ),
                ],
              );
            }),
          ],
        );
      }),
    );
  }
}

class _AreaColumn extends StatelessWidget {
  const _AreaColumn({required this.title, required this.skills, required this.lang});

  final String title;
  final List<Skill> skills;
  final String lang;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: double.infinity,
          padding: const EdgeInsets.only(bottom: 10),
          decoration: BoxDecoration(border: Border(bottom: BorderSide(color: p.ink, width: 2))),
          child: Semantics(
            header: true,
            child: Text(title, style: AppType.label(context).copyWith(fontSize: 17)),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in skills)
              Semantics(
                label: '${s.name.of(lang)}, '
                    '${s.level == SkillLevel.daily ? StringsAssetsConstants.skillsDaily : StringsAssetsConstants.skillsFamiliar}',
                excludeSemantics: true,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  decoration: BoxDecoration(
                    color: s.level == SkillLevel.daily ? p.surface : Colors.transparent,
                    borderRadius: BorderRadius.circular(3),
                    border: Border.all(color: p.line),
                  ),
                  child: Text(
                    s.name.of(lang),
                    style: s.level == SkillLevel.daily
                        ? AppType.label(context).copyWith(fontSize: 15, fontWeight: FontWeight.w600)
                        : AppType.body(context).copyWith(fontSize: 15, color: p.muted),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
