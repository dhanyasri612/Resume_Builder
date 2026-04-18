import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:url_launcher/url_launcher.dart';

import '../models/resume_section.dart';

// A4 at 96 dpi: 794 × 1123 px
const double _kA4Width = 794.0;
const double _kA4Height = 1123.0;
const double _kResumeHorizontalPadding = 20.0;
const double _kResumeTopPadding = 44.0;
const double _kResumeBottomPadding = 56.0;

enum _PreviewFontStyle { sans, serif, mono }

class ResumePreviewScreen extends StatefulWidget {
  const ResumePreviewScreen({
    super.key,
    required this.sections,
    required this.name,
    required this.headline,
    required this.email,
    required this.phone,
    required this.profileLinks,
    required this.photoUrl,
    this.photoBytes,
  });

  final List<ResumeSection> sections;
  final String name;
  final String headline;
  final String email;
  final String phone;
  final List<Map<String, String>> profileLinks;
  final String photoUrl;
  final Uint8List? photoBytes;

  @override
  State<ResumePreviewScreen> createState() => _ResumePreviewScreenState();
}

class _ResumePreviewScreenState extends State<ResumePreviewScreen> {
  late Uint8List? _photoBytes = widget.photoBytes;
  late String _photoUrl = widget.photoUrl;
  late final List<ResumeSection> _orderedSections = List<ResumeSection>.from(
    widget.sections,
  );

  double _letterSpacing = 0.8;
  double _lineSpacing = 1.55;
  double _sectionGap = 14;
  double _entryGap = 10;
  double _lineItemGap = 2;
  TextAlign _summaryAlign = TextAlign.justify;
  TextAlign _bodyAlign = TextAlign.left;
  TextAlign _headerAlign = TextAlign.left;
  _PreviewFontStyle _fontStyle = _PreviewFontStyle.sans;
  bool _emphasizeLabels = true;
  bool _showPhoto = true;
  bool _isDocumentEditMode = false;

  late String _nameText = widget.name;
  late String _headlineText = widget.headline;
  late String _emailText = widget.email;
  late String _phoneText = widget.phone;
  late final List<Map<String, String>> _profileLinkValues = widget.profileLinks
      .map(
        (item) => {
          'label': (item['label'] ?? '').trim(),
          'url': (item['url'] ?? '').trim(),
        },
      )
      .toList();

  List<ResumeSection> get sections => _orderedSections;
  String get name => _nameText;
  String get headline => _headlineText;
  String get email => _emailText;
  String get phone => _phoneText;
  List<Map<String, String>> get profileLinks => _profileLinkValues;

  bool get _hasPhoto {
    final hasLocal = _photoBytes != null && _photoBytes!.isNotEmpty;
    final hasUrl = _photoUrl.trim().isNotEmpty;
    return hasLocal || hasUrl;
  }

  bool get _showPhotoInLayout => _showPhoto && _hasPhoto;

  @override
  void initState() {
    super.initState();
    _showPhoto = _hasPhoto;
  }

  void _removePhoto() => setState(() {
    _photoBytes = null;
    _photoUrl = '';
    _showPhoto = false;
  });

  void _onReorderPreviewSections(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _orderedSections.removeAt(oldIndex);
      _orderedSections.insert(newIndex, item);
    });
  }

  List<Map<String, String>> get _activeProfileLinks => profileLinks
      .map(
        (l) => {
          'label': (l['label'] ?? '').trim(),
          'url': (l['url'] ?? '').trim(),
        },
      )
      .where((l) => l['url']!.isNotEmpty)
      .map(
        (l) => {
          'label': l['label']!.isEmpty ? 'Profile' : l['label']!,
          'url': l['url']!,
        },
      )
      .toList();

  Future<void> _launch(String value) async {
    final t = value.trim();
    if (t.isEmpty) return;
    final url = t.startsWith('http://') || t.startsWith('https://')
        ? t
        : 'https://$t';
    final uri = Uri.tryParse(url);
    if (uri == null) return;
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  }

  List<String> _parseLines(String text) =>
      text.split('\n').map((l) => l.trim()).where((l) => l.isNotEmpty).toList();

  bool _isCompactSection(ResumeSection section) {
    final noBody = section.description.trim().isEmpty;
    return (section.type == SectionType.certification ||
            section.type == SectionType.publication) &&
        noBody;
  }

  bool _shouldShowLinks(ResumeSection section) {
    return section.type != SectionType.projects && section.links.isNotEmpty;
  }

  double _entryGapFor(ResumeSection section) {
    return _isCompactSection(section)
        ? (_entryGap * 0.3).clamp(2, 8)
        : _entryGap;
  }

  double _sectionGapFor(ResumeSection section) {
    return _isCompactSection(section)
        ? (_sectionGap * 0.4).clamp(4, 12)
        : _sectionGap;
  }

  Widget _buildInlineEditor({
    required String initialValue,
    required ValueChanged<String> onChanged,
    TextStyle? style,
    int minLines = 1,
    int? maxLines = 1,
    TextAlign textAlign = TextAlign.left,
    String? hintText,
  }) {
    return TextFormField(
      initialValue: initialValue,
      onChanged: onChanged,
      minLines: minLines,
      maxLines: maxLines,
      textAlign: textAlign,
      style: style,
      decoration: InputDecoration(
        isDense: true,
        hintText: hintText,
        hintStyle: style?.copyWith(color: const Color(0xFF94A3B8)),
        border: InputBorder.none,
        enabledBorder: InputBorder.none,
        focusedBorder: const UnderlineInputBorder(
          borderSide: BorderSide(color: Color(0xFF94A3B8)),
        ),
        contentPadding: EdgeInsets.zero,
      ),
      cursorColor: const Color(0xFF0F3D5E),
    );
  }

  // ── On-screen section renderer ───────────────────────────────────────────

  /// Renders a section entry matching the image layout:
  /// - Title bold left  +  date right (same row)
  /// - Subtitle below title (if any)
  /// - Link tags [GitHub] [Live] right-aligned (if any)
  /// - Bullet description lines
  Widget _buildSectionEntry(BuildContext context, ResumeSection section) {
    final lines = _parseLines(section.description);
    final hasDate = section.date.trim().isNotEmpty;
    final hasScore = section.score.trim().isNotEmpty;
    final hasSubtitle = section.subtitle.trim().isNotEmpty;
    final hasLinks = _shouldShowLinks(section);
    final showEntryTitle = _shouldShowEntryTitle(section);
    final isEducation = section.type == SectionType.education;

    return Padding(
      padding: EdgeInsets.only(bottom: _entryGapFor(section)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (showEntryTitle || hasDate || hasLinks)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: showEntryTitle
                      ? _isDocumentEditMode
                            ? _buildInlineEditor(
                                initialValue: section.title,
                                onChanged: (value) => section.title = value,
                                style: _uiTextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                  letterSpacing: _letterSpacing * 0.12,
                                ),
                                hintText: 'Section title',
                              )
                            : Text(
                                section.title,
                                style: _uiTextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w700,
                                  color: const Color(0xFF0F172A),
                                  letterSpacing: _letterSpacing * 0.12,
                                ),
                              )
                      : const SizedBox.shrink(),
                ),
                if (hasDate) ...[
                  const SizedBox(width: 8),
                  _isDocumentEditMode
                      ? SizedBox(
                          width: 150,
                          child: _buildInlineEditor(
                            initialValue: section.date,
                            onChanged: (value) => section.date = value,
                            style: _uiTextStyle(
                              fontSize: 12,
                              color: Color(0xFF475569),
                            ),
                            textAlign: TextAlign.right,
                            hintText: 'Date',
                          ),
                        )
                      : Text(
                          section.date,
                          style: _uiTextStyle(
                            fontSize: 12,
                            color: Color(0xFF475569),
                          ),
                        ),
                ],
                if (hasLinks && !hasDate) ...[
                  const SizedBox(width: 8),
                  Wrap(
                    spacing: 4,
                    children: section.links.map((link) {
                      return GestureDetector(
                        onTap: () => _launch(link.url),
                        child: Text(
                          '[${link.label}]',
                          style: _uiTextStyle(
                            fontSize: 12,
                            color: Color(0xFF0F3D5E),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                ],
              ],
            ),
          if (isEducation && (hasSubtitle || hasScore || _isDocumentEditMode))
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _isDocumentEditMode
                        ? _buildInlineEditor(
                            initialValue: section.subtitle,
                            onChanged: (value) => section.subtitle = value,
                            style: _uiTextStyle(
                              fontSize: 12,
                              color: const Color(0xFF475569),
                            ),
                            hintText: 'Degree',
                          )
                        : Text(
                            section.subtitle,
                            style: _uiTextStyle(
                              fontSize: 12,
                              color: const Color(0xFF475569),
                            ),
                          ),
                  ),
                  const SizedBox(width: 8),
                  SizedBox(
                    width: 150,
                    child: _isDocumentEditMode
                        ? _buildInlineEditor(
                            initialValue: section.score,
                            onChanged: (value) => section.score = value,
                            style: _uiTextStyle(
                              fontSize: 12,
                              color: const Color(0xFF334155),
                              fontWeight: FontWeight.w600,
                            ),
                            textAlign: TextAlign.right,
                            hintText: 'CGPA / %',
                          )
                        : Text(
                            section.score,
                            textAlign: TextAlign.right,
                            style: _uiTextStyle(
                              fontSize: 12,
                              color: const Color(0xFF334155),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          // If both date and links, show links on next line right-aligned
          if (hasLinks && hasDate)
            Align(
              alignment: Alignment.centerRight,
              child: Wrap(
                spacing: 4,
                children: section.links.map((link) {
                  return GestureDetector(
                    onTap: () => _launch(link.url),
                    child: Text(
                      '[${link.label}]',
                      style: _uiTextStyle(
                        fontSize: 12,
                        color: Color(0xFF0F3D5E),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          if (!isEducation && hasSubtitle)
            Padding(
              padding: const EdgeInsets.only(top: 1),
              child: _isDocumentEditMode
                  ? _buildInlineEditor(
                      initialValue: section.subtitle,
                      onChanged: (value) => section.subtitle = value,
                      style: _uiTextStyle(
                        fontSize: 12,
                        color: const Color(0xFF475569),
                      ),
                      hintText: 'Subtitle',
                    )
                  : Text(
                      section.subtitle,
                      style: _uiTextStyle(
                        fontSize: 12,
                        color: const Color(0xFF475569),
                      ),
                    ),
            ),
          if (_isDocumentEditMode && !isEducation)
            _buildInlineEditor(
              initialValue: section.description,
              onChanged: (value) => section.description = value,
              minLines: 3,
              maxLines: null,
              style: _uiTextStyle(
                fontSize: 12,
                height: _lineSpacing,
                color: const Color(0xFF334155),
              ),
              hintText: 'Write section content here...',
            )
          else if (!isEducation && lines.isNotEmpty) ...[
            SizedBox(height: _lineItemGap + 1),
            ...lines.map(
              (line) => Padding(
                padding: EdgeInsets.only(bottom: _lineItemGap),
                child: _isBulletLine(line)
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            '• ',
                            style: TextStyle(
                              fontSize: 12,
                              color: Color(0xFF334155),
                            ),
                          ),
                          Expanded(
                            child: RichText(
                              textAlign: _bodyAlign,
                              text: TextSpan(
                                children: [
                                  _buildStyledInlineText(
                                    line,
                                    style: _uiTextStyle(
                                      fontSize: 12,
                                      height: _lineSpacing,
                                      color: const Color(0xFF334155),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      )
                    : RichText(
                        textAlign: _bodyAlign,
                        text: TextSpan(
                          children: [
                            _buildStyledInlineText(
                              line,
                              style: _uiTextStyle(
                                fontSize: 12,
                                height: _lineSpacing,
                                color: const Color(0xFF334155),
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ── PDF helpers ──────────────────────────────────────────────────────────

  String _sectionHeading(ResumeSection section) {
    if (section.type == SectionType.custom) {
      return section.title.trim().isEmpty ? 'Section' : section.title.trim();
    }
    return section.type.label;
  }

  bool _shouldShowEntryTitle(ResumeSection section) {
    final heading = _sectionHeading(section).trim().toLowerCase();
    final title = section.title.trim().toLowerCase();
    if (title.isEmpty) return false;
    return title != heading;
  }

  bool _isBulletLine(String line) =>
      line.startsWith('- ') || line.startsWith('* ') || line.startsWith('• ');

  String? get _fontFamily {
    switch (_fontStyle) {
      case _PreviewFontStyle.sans:
        return null;
      case _PreviewFontStyle.serif:
        return 'serif';
      case _PreviewFontStyle.mono:
        return 'monospace';
    }
  }

  TextStyle _uiTextStyle({
    required double fontSize,
    Color color = const Color(0xFF334155),
    FontWeight fontWeight = FontWeight.w400,
    double? height,
    double? letterSpacing,
    TextDecoration? decoration,
    Color? decorationColor,
  }) {
    return TextStyle(
      fontFamily: _fontFamily,
      fontSize: fontSize,
      color: color,
      fontWeight: fontWeight,
      height: height,
      letterSpacing: letterSpacing,
      decoration: decoration,
      decorationColor: decorationColor,
    );
  }

  pw.Font get _pdfRegularFont {
    switch (_fontStyle) {
      case _PreviewFontStyle.sans:
        return pw.Font.helvetica();
      case _PreviewFontStyle.serif:
        return pw.Font.times();
      case _PreviewFontStyle.mono:
        return pw.Font.courier();
    }
  }

  pw.Font get _pdfBoldFont {
    switch (_fontStyle) {
      case _PreviewFontStyle.sans:
        return pw.Font.helveticaBold();
      case _PreviewFontStyle.serif:
        return pw.Font.timesBold();
      case _PreviewFontStyle.mono:
        return pw.Font.courierBold();
    }
  }

  pw.TextStyle _pdfStyle({
    required double fontSize,
    bool bold = false,
    PdfColor color = PdfColors.black,
    double? letterSpacing,
  }) {
    return pw.TextStyle(
      font: bold ? _pdfBoldFont : _pdfRegularFont,
      fontSize: fontSize,
      color: color,
      letterSpacing: letterSpacing,
    );
  }

  InlineSpan _buildStyledInlineText(String line, {TextStyle? style}) {
    final baseStyle = style ?? _uiTextStyle(fontSize: 12, height: _lineSpacing);
    final text = line.replaceFirst(RegExp(r'^[-*•]\s*'), '');
    if (!_emphasizeLabels || !text.contains(':')) {
      return TextSpan(text: text, style: baseStyle);
    }
    final i = text.indexOf(':');
    if (i <= 0 || i > 40) {
      return TextSpan(text: text, style: baseStyle);
    }
    final left = text.substring(0, i + 1);
    final right = text.substring(i + 1).trimLeft();
    return TextSpan(
      style: baseStyle,
      children: [
        TextSpan(
          text: left,
          style: baseStyle.copyWith(fontWeight: FontWeight.w700),
        ),
        TextSpan(text: right.isEmpty ? '' : ' $right'),
      ],
    );
  }

  pw.InlineSpan _buildPdfStyledInlineText(String line) {
    final text = _pdfText(line.replaceFirst(RegExp(r'^[-*•]\s*'), ''));
    final base = _pdfStyle(fontSize: 9);
    if (!_emphasizeLabels || !text.contains(':')) {
      return pw.TextSpan(text: text, style: base);
    }
    final i = text.indexOf(':');
    if (i <= 0 || i > 40) {
      return pw.TextSpan(text: text, style: base);
    }
    final left = text.substring(0, i + 1);
    final right = text.substring(i + 1).trimLeft();
    return pw.TextSpan(
      style: base,
      children: [
        pw.TextSpan(text: left, style: _pdfStyle(fontSize: 9, bold: true)),
        pw.TextSpan(text: right.isEmpty ? '' : ' $right', style: base),
      ],
    );
  }

  String _pdfText(String value) {
    return value
        .replaceAll('\u2013', '-')
        .replaceAll('\u2014', '-')
        .replaceAll('\u2212', '-')
        .replaceAll('\u2022', '-')
        .replaceAll('\u2018', "'")
        .replaceAll('\u2019', "'")
        .replaceAll('\u201C', '"')
        .replaceAll('\u201D', '"')
        .replaceAll('\u2026', '...')
        .replaceAll('\u00A0', ' ');
  }

  pw.TextAlign _pdfAlignFor(TextAlign align) {
    switch (align) {
      case TextAlign.center:
        return pw.TextAlign.center;
      case TextAlign.justify:
        return pw.TextAlign.justify;
      default:
        return pw.TextAlign.left;
    }
  }

  String _normalizedUrl(String value) {
    final t = value.trim();
    if (t.isEmpty) return '';
    if (t.startsWith('http://') || t.startsWith('https://')) {
      return t;
    }
    return 'https://$t';
  }

  String? _safeWebDestination(String value) {
    final normalized = _normalizedUrl(value);
    if (normalized.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(normalized);
    if (uri == null || !uri.hasScheme || uri.host.trim().isEmpty) {
      return null;
    }
    return uri.toString();
  }

  String? _safeDestination(String value) {
    final trimmed = value.trim();
    if (trimmed.isEmpty) {
      return null;
    }
    final uri = Uri.tryParse(trimmed);
    if (uri == null || !uri.hasScheme) {
      return null;
    }
    return uri.toString();
  }

  pw.Widget _pdfLinkTag(String label, String url) {
    final destination = _safeWebDestination(url);
    final text = _pdfText('[$label]');
    if (destination == null) {
      return pw.Text(
        text,
        style: _pdfStyle(fontSize: 9, bold: true, color: PdfColors.blue700),
      );
    }
    return pw.UrlLink(
      destination: destination,
      child: pw.Text(
        text,
        style: _pdfStyle(fontSize: 9, bold: true, color: PdfColors.blue700),
      ),
    );
  }

  pw.Widget _buildPdfHeaderContacts(List<Map<String, String>> activeLinks) {
    final widgets = <pw.Widget>[];

    void addDivider() {
      if (widgets.isNotEmpty) {
        widgets.add(
          pw.Text(
            '  |  ',
            style: _pdfStyle(fontSize: 9, color: PdfColors.blueGrey700),
          ),
        );
      }
    }

    for (final link in activeLinks) {
      final destination = _safeWebDestination(link['url'] ?? '');
      addDivider();
      final labelText = _pdfText(link['label'] ?? 'Profile');
      widgets.add(
        destination == null
            ? pw.Text(
                labelText,
                style: _pdfStyle(fontSize: 9, color: PdfColors.blue700),
              )
            : pw.UrlLink(
                destination: destination,
                child: pw.Text(
                  labelText,
                  style: _pdfStyle(fontSize: 9, color: PdfColors.blue700),
                ),
              ),
      );
    }

    if (email.trim().isNotEmpty) {
      final emailDestination = _safeDestination('mailto:${email.trim()}');
      addDivider();
      final emailText = _pdfText(email.trim());
      widgets.add(
        emailDestination == null
            ? pw.Text(emailText, style: _pdfStyle(fontSize: 9))
            : pw.UrlLink(
                destination: emailDestination,
                child: pw.Text(emailText, style: _pdfStyle(fontSize: 9)),
              ),
      );
    }

    if (phone.trim().isNotEmpty) {
      final phoneDestination = _safeDestination('tel:${phone.trim()}');
      addDivider();
      final phoneText = _pdfText(phone.trim());
      widgets.add(
        phoneDestination == null
            ? pw.Text(phoneText, style: _pdfStyle(fontSize: 9))
            : pw.UrlLink(
                destination: phoneDestination,
                child: pw.Text(phoneText, style: _pdfStyle(fontSize: 9)),
              ),
      );
    }

    return pw.Wrap(children: widgets);
  }

  pw.Widget _buildPdfDocumentContent({
    required pw.ImageProvider? pdfPhoto,
    required List<Map<String, String>> activeLinks,
  }) {
    return pw.Column(
      mainAxisSize: pw.MainAxisSize.min,
      crossAxisAlignment: pw.CrossAxisAlignment.start,
      children: [
        // Header
        pw.Row(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Expanded(
              child: pw.Column(
                crossAxisAlignment: _headerAlign == TextAlign.center
                    ? pw.CrossAxisAlignment.center
                    : pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    _pdfText(name.isEmpty ? 'YOUR NAME' : name.toUpperCase()),
                    style: _pdfStyle(
                      fontSize: 22,
                      bold: true,
                      letterSpacing: 0.5,
                    ),
                    textAlign: _pdfAlignFor(_headerAlign),
                  ),
                  pw.SizedBox(height: 4),
                  _buildPdfHeaderContacts(activeLinks),
                ],
              ),
            ),
            if (_showPhotoInLayout && pdfPhoto != null) ...[
              pw.SizedBox(width: 14),
              pw.Container(
                width: 90,
                height: 108,
                decoration: pw.BoxDecoration(
                  border: pw.Border.all(
                    color: PdfColors.blueGrey200,
                    width: 0.8,
                  ),
                ),
                alignment: pw.Alignment.center,
                child: pw.Image(pdfPhoto, fit: pw.BoxFit.cover),
              ),
            ],
          ],
        ),
        pw.SizedBox(height: 10),
        pw.Divider(thickness: 0.8, color: PdfColors.blueGrey600),
        pw.SizedBox(height: 8),

        // Summary
        pw.Text(
          _pdfText('Summary'),
          style: _pdfStyle(fontSize: 11, bold: true),
        ),
        pw.SizedBox(height: 2),
        pw.Divider(thickness: 0.4, color: PdfColors.blueGrey300),
        pw.SizedBox(height: 4),
        pw.Text(
          _pdfText(headline),
          style: _pdfStyle(fontSize: 9),
          textAlign: _pdfAlignFor(_summaryAlign),
        ),
        pw.SizedBox(height: 10),

        // Sections
        ...[
          for (var i = 0; i < sections.length; i++)
            _buildPdfSectionBlock(
              sections[i],
              showHeading:
                  i == 0 ||
                  _sectionHeading(sections[i - 1]) !=
                      _sectionHeading(sections[i]),
            ),
        ],
      ],
    );
  }

  pw.Widget _buildPdfSectionEntry(ResumeSection section) {
    final lines = _parseLines(section.description);
    final hasDate = section.date.trim().isNotEmpty;
    final hasScore = section.score.trim().isNotEmpty;
    final hasSubtitle = section.subtitle.trim().isNotEmpty;
    final hasLinks = _shouldShowLinks(section);
    final showEntryTitle = _shouldShowEntryTitle(section);
    final isEducation = section.type == SectionType.education;

    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: _entryGapFor(section) * 0.8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (showEntryTitle || hasDate || hasLinks)
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: showEntryTitle
                      ? pw.Text(
                          _pdfText(section.title),
                          style: _pdfStyle(
                            fontSize: 10,
                            bold: true,
                            letterSpacing: _letterSpacing * 0.12,
                          ),
                        )
                      : pw.SizedBox(),
                ),
                if (hasDate)
                  pw.Text(
                    _pdfText(section.date),
                    style: _pdfStyle(fontSize: 9),
                  ),
                if (hasLinks && !hasDate)
                  pw.Wrap(
                    spacing: 4,
                    children: section.links
                        .map((l) => _pdfLinkTag(l.label, l.url))
                        .toList(),
                  ),
              ],
            ),
          if (hasLinks && hasDate)
            pw.Align(
              alignment: pw.Alignment.centerRight,
              child: pw.Wrap(
                spacing: 4,
                children: section.links
                    .map((l) => _pdfLinkTag(l.label, l.url))
                    .toList(),
              ),
            ),
          if (isEducation && (hasSubtitle || hasScore))
            pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Expanded(
                  child: pw.Text(
                    _pdfText(section.subtitle),
                    style: _pdfStyle(fontSize: 9),
                  ),
                ),
                if (hasScore)
                  pw.Text(
                    _pdfText(section.score),
                    style: _pdfStyle(fontSize: 9, bold: true),
                  ),
              ],
            ),
          if (!isEducation && hasSubtitle)
            pw.Text(_pdfText(section.subtitle), style: _pdfStyle(fontSize: 9)),
          if (!isEducation && lines.isNotEmpty) ...[
            pw.SizedBox(height: (_lineItemGap + 1) * 0.8),
            ...lines.map(
              (line) => pw.Padding(
                padding: pw.EdgeInsets.only(bottom: _lineItemGap * 0.8),
                child: _isBulletLine(line)
                    ? pw.Row(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text('- ', style: _pdfStyle(fontSize: 9)),
                          pw.Expanded(
                            child: pw.RichText(
                              text: pw.TextSpan(
                                children: [_buildPdfStyledInlineText(line)],
                              ),
                            ),
                          ),
                        ],
                      )
                    : pw.RichText(
                        text: pw.TextSpan(
                          children: [_buildPdfStyledInlineText(line)],
                        ),
                      ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  pw.Widget _buildPdfSectionBlock(
    ResumeSection section, {
    bool showHeading = true,
  }) {
    return pw.Padding(
      padding: pw.EdgeInsets.only(bottom: _sectionGapFor(section) * 0.8),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          if (showHeading) ...[
            pw.Text(
              _pdfText(_sectionHeading(section).toUpperCase()),
              style: _pdfStyle(
                fontSize: 10,
                bold: true,
                letterSpacing: _letterSpacing,
              ),
            ),
            pw.SizedBox(height: 2),
            pw.Divider(thickness: 0.5, color: PdfColors.blueGrey400),
            pw.SizedBox(height: 4),
          ],
          _buildPdfSectionEntry(section),
        ],
      ),
    );
  }

  Future<void> _downloadResumePdf() async {
    final activeLinks = _activeProfileLinks;
    pw.ImageProvider? pdfPhoto;
    if (_photoBytes != null && _photoBytes!.isNotEmpty) {
      pdfPhoto = pw.MemoryImage(_photoBytes!);
    } else if (_photoUrl.trim().isNotEmpty) {
      try {
        pdfPhoto = await networkImage(_photoUrl.trim());
      } catch (_) {
        pdfPhoto = null;
      }
    }

    await Printing.layoutPdf(
      onLayout: (format) async {
        final doc = pw.Document();
        final pageFormat = PdfPageFormat.a4;
        const margin = pw.EdgeInsets.symmetric(horizontal: 16, vertical: 36);
        final contentWidth = pageFormat.width - margin.left - margin.right;
        final contentHeight = pageFormat.height - margin.top - margin.bottom;

        doc.addPage(
          pw.Page(
            pageFormat: pageFormat,
            margin: margin,
            build: (ctx) {
              return pw.SizedBox(
                width: contentWidth,
                height: contentHeight,
                child: pw.FittedBox(
                  fit: pw.BoxFit.contain,
                  alignment: pw.Alignment.topCenter,
                  child: pw.SizedBox(
                    width: contentWidth,
                    child: _buildPdfDocumentContent(
                      pdfPhoto: pdfPhoto,
                      activeLinks: activeLinks,
                    ),
                  ),
                ),
              );
            },
          ),
        );
        return doc.save();
      },
    );
  }

  // ── Photo widget ─────────────────────────────────────────────────────────

  Widget _buildPhotoBox() {
    final hasLocal = _photoBytes != null && _photoBytes!.isNotEmpty;
    final hasUrl = _photoUrl.trim().isNotEmpty;
    final hasPhoto = hasLocal || hasUrl;

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          width: 100,
          height: 120,
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFCBD5E1)),
            color: const Color(0xFFF8FAFC),
          ),
          child: hasLocal
              ? Image.memory(_photoBytes!, fit: BoxFit.cover)
              : hasUrl
              ? Image.network(
                  _photoUrl,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => const Center(
                    child: Text(
                      'PHOTO',
                      style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                    ),
                  ),
                )
              : const Center(
                  child: Text(
                    'PHOTO',
                    style: TextStyle(fontSize: 11, color: Color(0xFF94A3B8)),
                  ),
                ),
        ),
        if (hasPhoto)
          Positioned(
            top: -8,
            right: -8,
            child: GestureDetector(
              onTap: _removePhoto,
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(
                  color: Color(0xFFEF4444),
                  shape: BoxShape.circle,
                ),
                child: const Icon(Icons.close, size: 13, color: Colors.white),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _openLayoutControls() async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            final maxHeight = MediaQuery.of(context).size.height * 0.88;
            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxHeight: maxHeight),
                child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(
                    20,
                    18,
                    20,
                    20 + MediaQuery.of(context).viewInsets.bottom,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Layout Controls',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Show photo',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Switch(
                            value: _showPhotoInLayout,
                            onChanged: _hasPhoto
                                ? (value) {
                                    setState(() => _showPhoto = value);
                                    setModalState(() {});
                                  }
                                : null,
                          ),
                        ],
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _hasPhoto
                            ? 'Turn this off to make the header full-width.'
                            : 'No photo available right now.',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF64748B),
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text('Letter spacing'),
                      Slider(
                        value: _letterSpacing,
                        min: 0,
                        max: 2,
                        divisions: 20,
                        label: _letterSpacing.toStringAsFixed(1),
                        onChanged: (value) {
                          setState(() => _letterSpacing = value);
                          setModalState(() {});
                        },
                      ),
                      const Text('Line spacing'),
                      Slider(
                        value: _lineSpacing,
                        min: 1.2,
                        max: 2,
                        divisions: 16,
                        label: _lineSpacing.toStringAsFixed(2),
                        onChanged: (value) {
                          setState(() => _lineSpacing = value);
                          setModalState(() {});
                        },
                      ),
                      const Text('Section spacing'),
                      Slider(
                        value: _sectionGap,
                        min: 8,
                        max: 24,
                        divisions: 16,
                        label: _sectionGap.round().toString(),
                        onChanged: (value) {
                          setState(() => _sectionGap = value);
                          setModalState(() {});
                        },
                      ),
                      const Text('Entry spacing (within section)'),
                      Slider(
                        value: _entryGap,
                        min: 4,
                        max: 18,
                        divisions: 14,
                        label: _entryGap.toStringAsFixed(0),
                        onChanged: (value) {
                          setState(() => _entryGap = value);
                          setModalState(() {});
                        },
                      ),
                      const Text('Line item spacing'),
                      Slider(
                        value: _lineItemGap,
                        min: 0,
                        max: 8,
                        divisions: 16,
                        label: _lineItemGap.toStringAsFixed(1),
                        onChanged: (value) {
                          setState(() => _lineItemGap = value);
                          setModalState(() {});
                        },
                      ),
                      const SizedBox(height: 6),
                      const Text('Font style'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Sans'),
                            selected: _fontStyle == _PreviewFontStyle.sans,
                            onSelected: (_) {
                              setState(
                                () => _fontStyle = _PreviewFontStyle.sans,
                              );
                              setModalState(() {});
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Serif'),
                            selected: _fontStyle == _PreviewFontStyle.serif,
                            onSelected: (_) {
                              setState(
                                () => _fontStyle = _PreviewFontStyle.serif,
                              );
                              setModalState(() {});
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Monospace'),
                            selected: _fontStyle == _PreviewFontStyle.mono,
                            onSelected: (_) {
                              setState(
                                () => _fontStyle = _PreviewFontStyle.mono,
                              );
                              setModalState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Auto-bold labels (e.g. Languages:)',
                              style: TextStyle(fontWeight: FontWeight.w600),
                            ),
                          ),
                          Switch(
                            value: _emphasizeLabels,
                            onChanged: (value) {
                              setState(() => _emphasizeLabels = value);
                              setModalState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Header alignment'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Left'),
                            selected: _headerAlign == TextAlign.left,
                            onSelected: (_) {
                              setState(() => _headerAlign = TextAlign.left);
                              setModalState(() {});
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Center'),
                            selected: _headerAlign == TextAlign.center,
                            onSelected: (_) {
                              setState(() => _headerAlign = TextAlign.center);
                              setModalState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Body alignment'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Left'),
                            selected: _bodyAlign == TextAlign.left,
                            onSelected: (_) {
                              setState(() => _bodyAlign = TextAlign.left);
                              setModalState(() {});
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Justify'),
                            selected: _bodyAlign == TextAlign.justify,
                            onSelected: (_) {
                              setState(() => _bodyAlign = TextAlign.justify);
                              setModalState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Text('Summary alignment'),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 8,
                        children: [
                          ChoiceChip(
                            label: const Text('Left'),
                            selected: _summaryAlign == TextAlign.left,
                            onSelected: (_) {
                              setState(() => _summaryAlign = TextAlign.left);
                              setModalState(() {});
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Center'),
                            selected: _summaryAlign == TextAlign.center,
                            onSelected: (_) {
                              setState(() => _summaryAlign = TextAlign.center);
                              setModalState(() {});
                            },
                          ),
                          ChoiceChip(
                            label: const Text('Justify'),
                            selected: _summaryAlign == TextAlign.justify,
                            onSelected: (_) {
                              setState(() => _summaryAlign = TextAlign.justify);
                              setModalState(() {});
                            },
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  // ── Build ─────────────────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final activeLinks = _activeProfileLinks;

    final sectionHeadStyle = TextStyle(
      fontFamily: _fontFamily,
      fontSize: 13,
      fontWeight: FontWeight.w800,
      color: const Color(0xFF0F172A),
      letterSpacing: _letterSpacing,
    );

    final bodyStyle = TextStyle(
      fontFamily: _fontFamily,
      fontSize: 12,
      height: _lineSpacing,
      color: const Color(0xFF1E293B),
    );

    // Header contact line: GitHub | LinkedIn | email | phone
    final contactParts = [
      ...activeLinks.map((l) => l['label']!),
      if (email.trim().isNotEmpty) email.trim(),
      if (phone.trim().isNotEmpty) phone.trim(),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFFDDE3EC),
      appBar: AppBar(
        backgroundColor: const Color(0xFF0F3D5E),
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Resume Preview',
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
        actions: [
          IconButton(
            tooltip: _isDocumentEditMode
                ? 'Exit document edit'
                : 'Edit document',
            onPressed: () {
              setState(() {
                _isDocumentEditMode = !_isDocumentEditMode;
              });
            },
            icon: Icon(
              _isDocumentEditMode
                  ? Icons.edit_off_rounded
                  : Icons.edit_note_rounded,
            ),
          ),
          IconButton(
            tooltip: 'Layout controls',
            onPressed: _openLayoutControls,
            icon: const Icon(Icons.tune_rounded),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: ElevatedButton.icon(
              onPressed: _downloadResumePdf,
              icon: const Icon(Icons.download_rounded, size: 18),
              label: const Text('Download PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFCB9B45),
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 38),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                textStyle: const TextStyle(
                  fontWeight: FontWeight.w700,
                  fontSize: 13,
                ),
              ),
            ),
          ),
        ],
      ),
      body: LayoutBuilder(
        builder: (context, constraints) {
          final availableWidth = constraints.maxWidth;
          final hPad = availableWidth > 860 ? 40.0 : 16.0;
          final pageMaxWidth = availableWidth - hPad * 2;
          final scale = (pageMaxWidth / _kA4Width).clamp(0.4, 1.0);

          return SingleChildScrollView(
            padding: EdgeInsets.symmetric(horizontal: hPad, vertical: 28),
            child: Center(
              child: Column(
                children: [
                  // Zoom indicator
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black26,
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Text(
                      'A4  •  ${(scale * 100).round()}% zoom',
                      style: const TextStyle(
                        fontSize: 11,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),

                  // A4 page
                  Transform.scale(
                    scale: scale,
                    alignment: Alignment.topCenter,
                    child: SizedBox(
                      width: _kA4Width,
                      child: Container(
                        width: _kA4Width,
                        height: _kA4Height,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(
                          color: Colors.white,
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.25),
                              blurRadius: 32,
                              offset: const Offset(0, 12),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.fromLTRB(
                          _kResumeHorizontalPadding,
                          _kResumeTopPadding,
                          _kResumeHorizontalPadding,
                          _kResumeBottomPadding,
                        ),
                        child: Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(
                              maxWidth:
                                  _kA4Width - (_kResumeHorizontalPadding * 2),
                              maxHeight:
                                  _kA4Height -
                                  _kResumeTopPadding -
                                  _kResumeBottomPadding,
                            ),
                            child: SingleChildScrollView(
                              physics: const NeverScrollableScrollPhysics(),
                              child: DefaultTextStyle(
                                style: bodyStyle,
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // ── Header ────────────────────────────────
                                    Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                _headerAlign == TextAlign.center
                                                ? CrossAxisAlignment.center
                                                : CrossAxisAlignment.start,
                                            children: [
                                              // Name
                                              _isDocumentEditMode
                                                  ? _buildInlineEditor(
                                                      initialValue: name,
                                                      onChanged: (value) =>
                                                          _nameText = value,
                                                      style: _uiTextStyle(
                                                        fontSize: 26,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: 0.8,
                                                        color: Color(
                                                          0xFF0F172A,
                                                        ),
                                                      ),
                                                      textAlign: _headerAlign,
                                                      hintText: 'Your name',
                                                    )
                                                  : Text(
                                                      name.isEmpty
                                                          ? 'YOUR NAME'
                                                          : name.toUpperCase(),
                                                      style: _uiTextStyle(
                                                        fontSize: 26,
                                                        fontWeight:
                                                            FontWeight.w800,
                                                        letterSpacing: 0.8,
                                                        color: Color(
                                                          0xFF0F172A,
                                                        ),
                                                      ),
                                                      textAlign: _headerAlign,
                                                    ),
                                              const SizedBox(height: 5),
                                              // Links | email | phone — all inline
                                              if (_isDocumentEditMode)
                                                Wrap(
                                                  crossAxisAlignment:
                                                      WrapCrossAlignment.center,
                                                  spacing: 8,
                                                  runSpacing: 8,
                                                  children: [
                                                    if (activeLinks.isNotEmpty)
                                                      Text(
                                                        activeLinks
                                                            .map(
                                                              (l) =>
                                                                  l['label']!,
                                                            )
                                                            .join('  |  '),
                                                        style: _uiTextStyle(
                                                          fontSize: 12,
                                                          color: Color(
                                                            0xFF475569,
                                                          ),
                                                        ),
                                                      ),
                                                    SizedBox(
                                                      width: 210,
                                                      child: _buildInlineEditor(
                                                        initialValue: email,
                                                        onChanged: (value) =>
                                                            _emailText = value,
                                                        style: _uiTextStyle(
                                                          fontSize: 12,
                                                          color: Color(
                                                            0xFF475569,
                                                          ),
                                                        ),
                                                        hintText: 'Email',
                                                      ),
                                                    ),
                                                    SizedBox(
                                                      width: 140,
                                                      child: _buildInlineEditor(
                                                        initialValue: phone,
                                                        onChanged: (value) =>
                                                            _phoneText = value,
                                                        style: _uiTextStyle(
                                                          fontSize: 12,
                                                          color: Color(
                                                            0xFF475569,
                                                          ),
                                                        ),
                                                        hintText: 'Phone',
                                                      ),
                                                    ),
                                                  ],
                                                )
                                              else if (contactParts.isNotEmpty)
                                                _buildContactLine(
                                                  contactParts,
                                                  activeLinks,
                                                ),
                                            ],
                                          ),
                                        ),
                                        if (_showPhotoInLayout) ...[
                                          const SizedBox(width: 20),
                                          _buildPhotoBox(),
                                        ],
                                      ],
                                    ),

                                    const SizedBox(height: 14),
                                    const Divider(
                                      height: 1,
                                      thickness: 1,
                                      color: Color(0xFF0F172A),
                                    ),
                                    const SizedBox(height: 12),

                                    // ── Summary ───────────────────────────────
                                    Text('Summary', style: sectionHeadStyle),
                                    const SizedBox(height: 3),
                                    const Divider(
                                      height: 6,
                                      thickness: 0.5,
                                      color: Color(0xFFCBD5E1),
                                    ),
                                    const SizedBox(height: 4),
                                    _isDocumentEditMode
                                        ? _buildInlineEditor(
                                            initialValue: headline,
                                            onChanged: (value) =>
                                                _headlineText = value,
                                            minLines: 3,
                                            maxLines: null,
                                            style: TextStyle(
                                              fontFamily: _fontFamily,
                                              fontSize: 12,
                                              height: _lineSpacing,
                                              color: const Color(0xFF334155),
                                            ),
                                            textAlign: _summaryAlign,
                                            hintText:
                                                'Write your professional summary...',
                                          )
                                        : Text(
                                            headline,
                                            style: TextStyle(
                                              fontFamily: _fontFamily,
                                              fontSize: 12,
                                              height: _lineSpacing,
                                              color: const Color(0xFF334155),
                                            ),
                                            textAlign: _summaryAlign,
                                          ),
                                    const SizedBox(height: 14),

                                    // ── Sections ──────────────────────────────
                                    ReorderableListView.builder(
                                      shrinkWrap: true,
                                      physics:
                                          const NeverScrollableScrollPhysics(),
                                      itemCount: sections.length,
                                      onReorder: _onReorderPreviewSections,
                                      buildDefaultDragHandles: false,
                                      itemBuilder: (context, index) {
                                        final section = sections[index];
                                        final heading = _sectionHeading(
                                          section,
                                        );
                                        final showHeading =
                                            index == 0 ||
                                            _sectionHeading(
                                                  sections[index - 1],
                                                ) !=
                                                heading;
                                        return Padding(
                                          key: ValueKey(
                                            'preview-${section.id}',
                                          ),
                                          padding: EdgeInsets.only(
                                            bottom: _sectionGapFor(section),
                                          ),
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              if (showHeading) ...[
                                                Row(
                                                  children: [
                                                    Expanded(
                                                      child: Text(
                                                        heading,
                                                        style: sectionHeadStyle,
                                                      ),
                                                    ),
                                                    ReorderableDragStartListener(
                                                      index: index,
                                                      child: const Padding(
                                                        padding:
                                                            EdgeInsets.only(
                                                              left: 8,
                                                            ),
                                                        child: Icon(
                                                          Icons
                                                              .drag_indicator_rounded,
                                                          color: Color(
                                                            0xFF94A3B8,
                                                          ),
                                                        ),
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                                const SizedBox(height: 3),
                                                const Divider(
                                                  height: 6,
                                                  thickness: 0.5,
                                                  color: Color(0xFFCBD5E1),
                                                ),
                                                const SizedBox(height: 4),
                                              ] else
                                                Align(
                                                  alignment:
                                                      Alignment.centerRight,
                                                  child: ReorderableDragStartListener(
                                                    index: index,
                                                    child: const Padding(
                                                      padding: EdgeInsets.only(
                                                        bottom: 2,
                                                      ),
                                                      child: Icon(
                                                        Icons
                                                            .drag_indicator_rounded,
                                                        color: Color(
                                                          0xFF94A3B8,
                                                        ),
                                                      ),
                                                    ),
                                                  ),
                                                ),
                                              _buildSectionEntry(
                                                context,
                                                section,
                                              ),
                                            ],
                                          ),
                                        );
                                      },
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(height: _kA4Height * (1 - scale) + 28),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// Builds the contact line: GitHub | LinkedIn | email | phone
  /// Profile link labels are tappable.
  Widget _buildContactLine(
    List<String> parts,
    List<Map<String, String>> activeLinks,
  ) {
    final widgets = <Widget>[];
    for (var i = 0; i < parts.length; i++) {
      if (i > 0) {
        widgets.add(
          Text(
            '  |  ',
            style: _uiTextStyle(fontSize: 12, color: const Color(0xFF475569)),
          ),
        );
      }
      final part = parts[i];
      // Check if this part is a profile link label
      final matchedLink = activeLinks.firstWhere(
        (l) => l['label'] == part,
        orElse: () => {},
      );
      if (matchedLink.isNotEmpty) {
        widgets.add(
          GestureDetector(
            onTap: () => _launch(matchedLink['url']!),
            child: Text(
              part,
              style: _uiTextStyle(
                fontSize: 12,
                color: const Color(0xFF0F3D5E),
                fontWeight: FontWeight.w600,
                decoration: TextDecoration.underline,
                decorationColor: const Color(0xFF0F3D5E),
              ),
            ),
          ),
        );
      } else {
        widgets.add(
          Text(
            part,
            style: _uiTextStyle(fontSize: 12, color: const Color(0xFF475569)),
          ),
        );
      }
    }
    return Wrap(
      alignment: _headerAlign == TextAlign.center
          ? WrapAlignment.center
          : WrapAlignment.start,
      children: widgets,
    );
  }
}
