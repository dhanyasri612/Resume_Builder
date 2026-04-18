import 'package:flutter/material.dart';

import '../models/resume_section.dart';

class _LinkInput {
  _LinkInput({String label = '', String url = ''})
    : labelCtrl = TextEditingController(text: label),
      urlCtrl = TextEditingController(text: url);

  final TextEditingController labelCtrl;
  final TextEditingController urlCtrl;

  SectionLink toSectionLink() =>
      SectionLink(label: labelCtrl.text.trim(), url: urlCtrl.text.trim());

  void dispose() {
    labelCtrl.dispose();
    urlCtrl.dispose();
  }
}

class SectionEditorResult {
  SectionEditorResult({
    required this.type,
    required this.title,
    required this.subtitle,
    required this.date,
    required this.score,
    required this.description,
    required this.links,
  });

  final SectionType type;
  final String title;
  final String subtitle;
  final String date;
  final String score;
  final String description;
  final List<SectionLink> links;
}

class SectionEditorSheet extends StatefulWidget {
  const SectionEditorSheet({super.key, this.initialSection});

  final ResumeSection? initialSection;

  @override
  State<SectionEditorSheet> createState() => _SectionEditorSheetState();
}

class _SectionEditorSheetState extends State<SectionEditorSheet> {
  late final TextEditingController _titleCtrl;
  late final TextEditingController _subtitleCtrl;
  late final TextEditingController _dateCtrl;
  late final TextEditingController _scoreCtrl;
  late final TextEditingController _descCtrl;
  late SectionType _type;
  late final List<_LinkInput> _links;

  @override
  void initState() {
    super.initState();
    final s = widget.initialSection;
    _titleCtrl = TextEditingController(text: s?.title ?? '');
    _subtitleCtrl = TextEditingController(text: s?.subtitle ?? '');
    _dateCtrl = TextEditingController(text: s?.date ?? '');
    _scoreCtrl = TextEditingController(text: s?.score ?? '');
    _descCtrl = TextEditingController(text: s?.description ?? '');
    _type = s?.type ?? SectionType.education;
    _links = s != null && s.links.isNotEmpty
        ? s.links.map((l) => _LinkInput(label: l.label, url: l.url)).toList()
        : [];
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _subtitleCtrl.dispose();
    _dateCtrl.dispose();
    _scoreCtrl.dispose();
    _descCtrl.dispose();
    for (final l in _links) {
      l.dispose();
    }
    super.dispose();
  }

  void _addLink() => setState(() => _links.add(_LinkInput()));

  void _removeLink(int i) {
    setState(() {
      _links.removeAt(i).dispose();
    });
  }

  void _submit() {
    final title = _titleCtrl.text.trim();
    final description = _descCtrl.text.trim();

    if (title.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill in title.')));
      return;
    }

    final links = _links
        .map((l) => l.toSectionLink())
        .where((l) => l.label.isNotEmpty || l.url.isNotEmpty)
        .toList();

    Navigator.pop(
      context,
      SectionEditorResult(
        type: _type,
        title: title,
        subtitle: _subtitleCtrl.text.trim(),
        date: _dateCtrl.text.trim(),
        score: _scoreCtrl.text.trim(),
        description: description,
        links: links,
      ),
    );
  }

  // Whether this section type benefits from subtitle/date/links fields
  bool get _showSubtitleDate =>
      _type == SectionType.education ||
      _type == SectionType.experience ||
      _type == SectionType.projects ||
      _type == SectionType.publication ||
      _type == SectionType.certification ||
      _type == SectionType.custom;

  bool get _showLinks => _type != SectionType.education;

  bool get _showScoreField => _type == SectionType.education;

  bool get _showDescriptionField => _type != SectionType.education;

  Widget _sectionLabel(String text) => Padding(
    padding: const EdgeInsets.only(top: 14, bottom: 6),
    child: Text(
      text,
      style: const TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w700,
        letterSpacing: 0.8,
        color: Color(0xFF64748B),
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.initialSection != null;
    final insets = MediaQuery.of(context).viewInsets;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + insets.bottom),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Drag handle
              Center(
                child: Container(
                  width: 54,
                  height: 5,
                  decoration: BoxDecoration(
                    color: const Color(0xFFD1D9E4),
                    borderRadius: BorderRadius.circular(99),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Text(
                isEditing ? 'Edit Section' : 'Add New Section',
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 4),
              Text(
                'Use clear titles and concise plain-text details.',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 4),
              const Text(
                'Tip: add multiple entries of the same type (Projects, Education, Certifications) for clean alignment.',
                style: TextStyle(fontSize: 12, color: Color(0xFF64748B)),
              ),

              // ── Type ──────────────────────────────────────────────────
              _sectionLabel('SECTION TYPE'),
              DropdownButtonFormField<SectionType>(
                initialValue: _type,
                decoration: const InputDecoration(labelText: 'Type'),
                items: SectionType.values
                    .map(
                      (t) => DropdownMenuItem(value: t, child: Text(t.label)),
                    )
                    .toList(),
                onChanged: (v) {
                  if (v != null) setState(() => _type = v);
                },
              ),

              // ── Title ─────────────────────────────────────────────────
              _sectionLabel('TITLE'),
              TextField(
                controller: _titleCtrl,
                decoration: InputDecoration(
                  labelText: _type == SectionType.projects
                      ? 'Project Name'
                      : _type == SectionType.experience
                      ? 'Company / Role'
                      : _type == SectionType.publication
                      ? 'Publication Title'
                      : _type == SectionType.certification
                      ? 'Certification / Award Name'
                      : _type == SectionType.education
                      ? 'Institution Name'
                      : 'Title',
                ),
              ),

              // ── Subtitle + Date (side by side) ────────────────────────
              if (_showSubtitleDate) ...[
                _sectionLabel('SUBTITLE  &  DATE / PERIOD'),
                Row(
                  children: [
                    Expanded(
                      flex: 3,
                      child: TextField(
                        controller: _subtitleCtrl,
                        decoration: InputDecoration(
                          labelText: _type == SectionType.education
                              ? 'Degree'
                              : _type == SectionType.experience
                              ? 'Role / Team'
                              : _type == SectionType.publication
                              ? 'Conference / Journal'
                              : _type == SectionType.certification
                              ? 'Issuer / Platform'
                              : 'Subtitle (optional)',
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: TextField(
                        controller: _dateCtrl,
                        decoration: const InputDecoration(
                          labelText: 'Date / Period',
                          hintText: '2023–2027',
                        ),
                      ),
                    ),
                  ],
                ),
                if (_showScoreField) ...[
                  const SizedBox(height: 10),
                  TextField(
                    controller: _scoreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Percentage / CGPA (Right side)',
                      hintText: 'CGPA: 8.86',
                    ),
                  ),
                ],
              ],

              // ── Description ───────────────────────────────────────────
              if (_showDescriptionField) ...[
                _sectionLabel('DESCRIPTION'),
                TextField(
                  controller: _descCtrl,
                  maxLines: 5,
                  decoration: const InputDecoration(
                    labelText: 'Description',
                    hintText:
                        'Write plain lines. Add bullets manually only if needed.',
                    alignLabelWithHint: true,
                  ),
                ),
              ],

              // ── Links (Projects / Experience) ─────────────────────────
              if (_showLinks) ...[
                Row(
                  children: [
                    Expanded(
                      child: _sectionLabel('LINKS  (e.g. GitHub, Live)'),
                    ),
                    TextButton.icon(
                      onPressed: _addLink,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add'),
                      style: TextButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        textStyle: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                if (_links.isEmpty)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(
                      'No links added. Tap Add to attach GitHub, Live, etc.',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey.shade500,
                      ),
                    ),
                  )
                else
                  ...List.generate(_links.length, (i) {
                    final link = _links[i];
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: TextField(
                              controller: link.labelCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Label',
                                hintText: 'GitHub',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            flex: 3,
                            child: TextField(
                              controller: link.urlCtrl,
                              decoration: const InputDecoration(
                                labelText: 'URL',
                                hintText: 'https://github.com/...',
                                contentPadding: EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 12,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          IconButton(
                            onPressed: () => _removeLink(i),
                            icon: const Icon(
                              Icons.remove_circle_outline,
                              color: Color(0xFFEF4444),
                              size: 20,
                            ),
                            padding: EdgeInsets.zero,
                            constraints: const BoxConstraints(
                              minWidth: 32,
                              minHeight: 32,
                            ),
                          ),
                        ],
                      ),
                    );
                  }),
              ],

              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _submit,
                  child: Text(isEditing ? 'Save Changes' : 'Add Section'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
