import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:my_portfolio/app/core/constants/strings_assets_constants.dart';
import 'package:my_portfolio/app/core/design/palette.dart';
import 'package:my_portfolio/app/data/career_repository.dart';
import 'package:my_portfolio/app/modules/mainpage/views/shared.dart';

/// Client quotes from career.json "testimonials". Shows nothing at all while
/// the list is empty, so visitors never see an empty box.
class FeedbackSection extends StatelessWidget {
  const FeedbackSection({super.key});

  @override
  Widget build(BuildContext context) {
    final repo = CareerRepository.to;
    return Obx(() {
      final quotes = repo.data.value.testimonials;
      final lang = repo.lang.value;
      if (quotes.isEmpty) return const SizedBox.shrink();
      final p = Palette.of(context);
      return SectionFrame(
        top: 120,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SectionHeading(title: StringsAssetsConstants.feedbackTitle),
            const SizedBox(height: 32),
            LayoutBuilder(builder: (context, c) {
              const gap = 24.0;
              final columns = c.maxWidth >= 900 ? 2 : 1;
              final width = (c.maxWidth - gap * (columns - 1)) / columns;
              return Wrap(
                spacing: gap,
                runSpacing: gap,
                children: [
                  for (final q in quotes)
                    SizedBox(
                      width: width,
                      child: Container(
                        padding: const EdgeInsetsDirectional.only(start: 20, top: 4, bottom: 4),
                        decoration: BoxDecoration(
                          border: BorderDirectional(start: BorderSide(color: p.brass, width: 3)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('“${q.quote.of(lang)}”',
                                style: AppType.lead(context).copyWith(fontSize: 19)),
                            const SizedBox(height: 14),
                            q.link == null
                                ? Text(q.name, style: AppType.label(context))
                                : InlineLink(label: q.name, onTap: () => openUrl(q.link!)),
                            if (q.role != null)
                              Text(q.role!.of(lang), style: AppType.caption(context)),
                          ],
                        ),
                      ),
                    ),
                ],
              );
            }),
          ],
        ),
      );
    });
  }
}
