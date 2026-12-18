import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:my_portfolio/app/core/constants/constant_url.dart';
import 'package:my_portfolio/app/core/constants/strings_assets_constants.dart';
import 'package:my_portfolio/app/core/design/palette.dart';
import 'package:my_portfolio/app/modules/contact/controllers/contact_controller.dart';
import 'package:my_portfolio/app/modules/mainpage/views/shared.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 900;
    const recruiters = _RecruiterCard();
    const project = _ProjectCard();
    return SectionFrame(
      top: 120,
      bottom: 0,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SectionHeading(
            title: StringsAssetsConstants.contactTitle,
            intro: StringsAssetsConstants.contactIntro,
          ),
          const SizedBox(height: 40),
          if (wide)
            const IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 4, child: recruiters),
                  SizedBox(width: 24),
                  Expanded(flex: 6, child: project),
                ],
              ),
            )
          else
            const Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [recruiters, SizedBox(height: 24), project],
            ),
          const SizedBox(height: 96),
          const _Footer(),
        ],
      ),
    );
  }
}

/// A titled panel used by both contact cards.
class _Card extends StatelessWidget {
  const _Card({required this.title, required this.text, required this.child});

  final String title;
  final String text;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      padding: EdgeInsets.all(Layout.isCompact(context) ? 20 : 28),
      decoration: BoxDecoration(
        color: p.surface,
        border: Border(top: BorderSide(color: p.forest, width: 3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(header: true, child: Text(title, style: AppType.h3(context))),
          const SizedBox(height: 6),
          Text(text, style: AppType.body(context)),
          const SizedBox(height: 24),
          child,
        ],
      ),
    );
  }
}

/// Everything a recruiter needs, with no form: CV, LinkedIn, GitHub, email.
class _RecruiterCard extends StatelessWidget {
  const _RecruiterCard();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return _Card(
      title: StringsAssetsConstants.forRecruiters,
      text: StringsAssetsConstants.forRecruitersText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          FilledButton.icon(
            onPressed: () => openUrl(UrlsConstants.cvUrl),
            icon: const Icon(Icons.download_outlined, size: 18),
            label: Text(StringsAssetsConstants.downloadCv),
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ExternalLinkButton(label: 'LinkedIn', url: UrlsConstants.linkedin),
              ExternalLinkButton(label: 'GitHub', url: UrlsConstants.github),
            ],
          ),
          const SizedBox(height: 24),
          FittedBox(
            fit: BoxFit.scaleDown,
            alignment: AlignmentDirectional.centerStart,
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: InlineLink(
                label: UrlsConstants.email,
                style: AppType.label(context).copyWith(fontSize: 17, color: p.forest),
                onTap: () => openUrl('mailto:${UrlsConstants.email}'),
              ),
            ),
          ),
          const SizedBox(height: 4),
          TextButton.icon(
            onPressed: () {
              Clipboard.setData(const ClipboardData(text: UrlsConstants.email));
              ScaffoldMessenger.of(context)
                ..hideCurrentSnackBar()
                ..showSnackBar(SnackBar(
                  content: Text(StringsAssetsConstants.copied),
                  behavior: SnackBarBehavior.floating,
                  width: 280,
                  duration: const Duration(seconds: 2),
                ));
            },
            style: TextButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 0)),
            icon: Icon(Icons.copy_outlined, size: 18, color: p.muted),
            label: Text(StringsAssetsConstants.copyEmail,
                style: AppType.caption(context).copyWith(color: p.ink)),
          ),
        ],
      ),
    );
  }
}

/// For clients: the project form, then Telegram and WhatsApp for those who
/// prefer to chat.
class _ProjectCard extends StatelessWidget {
  const _ProjectCard();

  @override
  Widget build(BuildContext context) {
    return _Card(
      title: StringsAssetsConstants.forProject,
      text: StringsAssetsConstants.forProjectText,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _ContactForm(),
          const SizedBox(height: 28),
          Text(StringsAssetsConstants.preferChat, style: AppType.caption(context)),
          const SizedBox(height: 10),
          const Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              ExternalLinkButton(label: 'Telegram', url: UrlsConstants.telegram),
              ExternalLinkButton(label: 'WhatsApp', url: UrlsConstants.whatsapp),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactForm extends GetView<ContactController> {
  const _ContactForm();

  /// Sent to the inbox in English, whatever language the page is in.
  static const _projectTypes = ['Mobile app', 'Website', 'Backend'];

  static final _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Form(
      key: controller.formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TextFormField(
            controller: controller.nameController,
            decoration: InputDecoration(labelText: StringsAssetsConstants.yourName),
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.name],
            onChanged: (_) => controller.clearResult(),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? StringsAssetsConstants.pleaseEnterName : null,
          ),
          const SizedBox(height: 16),
          TextFormField(
            controller: controller.emailController,
            decoration: InputDecoration(labelText: StringsAssetsConstants.yourEmail),
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const [AutofillHints.email],
            onChanged: (_) => controller.clearResult(),
            validator: (v) {
              if (v == null || v.trim().isEmpty) return StringsAssetsConstants.pleaseEnterEmail;
              if (!_emailPattern.hasMatch(v.trim())) return StringsAssetsConstants.pleaseEnterValidEmail;
              return null;
            },
          ),
          const SizedBox(height: 20),
          Text(StringsAssetsConstants.whatDoYouNeed, style: AppType.label(context)),
          const SizedBox(height: 10),
          Obx(() {
            final labels = StringsAssetsConstants.projectTypes.split('|');
            return Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (var i = 0; i < _projectTypes.length; i++)
                  ChoiceChip(
                    label: Text(i < labels.length ? labels[i].trim() : _projectTypes[i]),
                    selected: controller.projectType.value == _projectTypes[i],
                    showCheckmark: false,
                    selectedColor: p.forest,
                    backgroundColor: Colors.transparent,
                    side: BorderSide(color: controller.projectType.value == _projectTypes[i] ? p.forest : p.line),
                    labelStyle: AppType.label(context).copyWith(
                      fontSize: 14,
                      color: controller.projectType.value == _projectTypes[i] ? p.onForest : p.ink,
                    ),
                    onSelected: (on) {
                      controller.projectType.value = on ? _projectTypes[i] : null;
                      controller.clearResult();
                    },
                  ),
              ],
            );
          }),
          const SizedBox(height: 20),
          TextFormField(
            controller: controller.messageController,
            decoration: InputDecoration(
              labelText: StringsAssetsConstants.yourMessage,
              alignLabelWithHint: true,
            ),
            minLines: 4,
            maxLines: 10,
            onChanged: (_) => controller.clearResult(),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? StringsAssetsConstants.pleaseEnterMessage : null,
          ),
          const SizedBox(height: 20),
          Obx(() {
            final status = controller.status.value;
            final sending = status == SendStatus.sending;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilledButton(
                  onPressed: sending ? () {} : controller.submitForm,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (sending) ...[
                        SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2, color: p.onForest),
                        ),
                        const SizedBox(width: 10),
                      ],
                      Text(sending ? StringsAssetsConstants.sending : StringsAssetsConstants.bookCall),
                    ],
                  ),
                ),
                if (status == SendStatus.sent || status == SendStatus.failed) ...[
                  const SizedBox(height: 16),
                  Semantics(
                    liveRegion: true,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          status == SendStatus.sent ? Icons.check_circle_outline : Icons.error_outline,
                          size: 20,
                          color: status == SendStatus.sent ? p.forest : p.danger,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            status == SendStatus.sent
                                ? StringsAssetsConstants.sent
                                : StringsAssetsConstants.sendFailed,
                            style: AppType.body(context).copyWith(
                              color: status == SendStatus.sent ? p.ink : p.danger,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          }),
        ],
      ),
    );
  }
}

class _Footer extends StatelessWidget {
  const _Footer();

  @override
  Widget build(BuildContext context) {
    final p = Palette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 28),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: p.mist))),
      child: Text(
        '© ${DateTime.now().year} ${StringsAssetsConstants.fullName}. ${StringsAssetsConstants.footer}',
        style: AppType.caption(context),
      ),
    );
  }
}
