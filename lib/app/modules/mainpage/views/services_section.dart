import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_portfolio/app/core/constants/strings_assets_constants.dart';
import 'package:my_portfolio/app/core/design/palette.dart';
import 'package:my_portfolio/app/data/career_data.dart';
import 'package:my_portfolio/app/data/career_repository.dart';
import 'package:my_portfolio/app/modules/mainpage/controllers/mainpage_controller.dart';
import 'package:my_portfolio/app/modules/mainpage/views/shared.dart';

/// "What I can do for you": service cards from career.json, each with a
/// project as proof, then how working together goes.
class ServicesSection extends GetView<MainpageController> {
  const ServicesSection({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CareerRepository.to;
    return SectionFrame(
      top: 120,
      child: Obx(() {
        final data = repo.data.value;
        final lang = repo.lang.value;
        if (data.services.isEmpty) return const SizedBox.shrink();
        final projects = {for (final p in data.projects) p.id: p};

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(
              title: StringsAssetsConstants.servicesTitle,
              intro: StringsAssetsConstants.servicesIntro,
            ),
            const SizedBox(height: 36),
            LayoutBuilder(builder: (context, c) {
              const gap = 20.0;
              final columns = c.maxWidth >= 900 ? 3 : (c.maxWidth >= 600 ? 2 : 1);
              final width = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (var i = 0; i < data.services.length; i++)
                    SizedBox(
                      width: width,
                      child: _ServiceCard(
                        number: i + 1,
                        service: data.services[i],
                        lang: lang,
                        proof: [
                          for (final id in data.services[i].proof)
                            if (projects[id] != null) projects[id]!,
                        ],
                        onProof: controller.showProject,
                      ),
                    ),
                ],
              );
            }),
            const SizedBox(height: 48),
            const _Steps(),
            const SizedBox(height: 36),
            Wrap(
              spacing: 24,
              runSpacing: 16,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                FilledButton(
                  onPressed: () => controller.scrollTo(Section.contact),
                  child: Text(StringsAssetsConstants.startProject),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(StringsAssetsConstants.freeCall, style: AppType.label(context)),
                    const SizedBox(height: 2),
                    Text(StringsAssetsConstants.workLanguages, style: AppType.caption(context)),
                  ],
                ),
              ],
            ),
          ],
        );
      }),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.number,
    required this.service,
    required this.lang,
    required this.proof,
    required this.onProof,
  });

  final int number;
  final Service service;
  final String lang;
  final List<Project> proof;
  final ValueChanged<String> onProof;

  /// "DHPay - Digital Gift Card…" → "DHPay".
  static String _shortName(Project p, String lang) => p.title.of(lang).split(' - ').first.trim();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.forest, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(number.toString().padLeft(2, '0'),
              style: AppType.caption(context).copyWith(color: p.brassText, fontWeight: FontWeight.w600)),
          const SizedBox(height: 10),
          Text(service.title.of(lang), style: AppType.h3(context)),
          const SizedBox(height: 10),
          Text(service.text.of(lang), style: AppType.body(context)),
          if (proof.isNotEmpty) ...[
            const SizedBox(height: 18),
            Wrap(
              spacing: 14,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('${StringsAssetsConstants.seeIt}:', style: AppType.caption(context)),
                for (final pr in proof)
                  InlineLink(
                    label: _shortName(pr, lang),
                    style: AppType.label(context).copyWith(fontSize: 14, color: p.forest),
                    onTap: () => onProof(pr.id),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

/// Talk → Plan and quote → Build → Launch, as numbered steps.
class _Steps extends StatelessWidget {
  const _Steps();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    final steps = StringsAssetsConstants.steps.split('|');
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < steps.length; i++) ...[
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.forest, shape: BoxShape.circle),
                child: Text('${i + 1}',
                    style: AppType.caption(context).copyWith(color: p.onForest, fontWeight: FontWeight.w600)),
              ),
              const SizedBox(width: 10),
              Text(steps[i].trim(), style: AppType.label(context)),
            ],
          ),
          if (i < steps.length - 1)
            Icon(rtl ? Icons.arrow_back : Icons.arrow_forward, size: 16, color: p.muted),
        ],
      ],
    );
  }
}
