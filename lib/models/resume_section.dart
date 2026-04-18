enum SectionType {
  education,
  skills,
  projects,
  experience,
  publication,
  certification,
  custom,
}

extension SectionTypeLabel on SectionType {
  String get label {
    switch (this) {
      case SectionType.education:
        return 'Education';
      case SectionType.skills:
        return 'Skills';
      case SectionType.projects:
        return 'Projects';
      case SectionType.experience:
        return 'Experience';
      case SectionType.custom:
        return 'Custom';
      case SectionType.publication:
        return 'Publications';
      case SectionType.certification:
        return 'Certification';
    }
  }
}

/// A single link attached to a section entry (e.g. [GitHub], [Live]).
class SectionLink {
  SectionLink({required this.label, required this.url});

  final String label;
  final String url;

  Map<String, String> toMap() => {'label': label, 'url': url};

  factory SectionLink.fromMap(Map<dynamic, dynamic> map) => SectionLink(
    label: (map['label'] ?? '').toString().trim(),
    url: (map['url'] ?? '').toString().trim(),
  );
}

class ResumeSection {
  ResumeSection({
    required this.id,
    required this.type,
    required this.title,
    required this.description,
    this.subtitle = '',
    this.date = '',
    this.score = '',
    List<SectionLink>? links,
  }) : links = links ?? [];

  final String id;
  SectionType type;
  String title;

  /// Optional second line under the title (e.g. degree name, company role).
  String subtitle;

  /// Optional right-aligned date/tag (e.g. "2023–2027", "Jan 2025–Feb 2025").
  String date;

  /// Optional right-side second-line value (e.g. CGPA/Percentage in Education).
  String score;
  String description;

  /// Optional clickable link tags shown to the right of the title row.
  List<SectionLink> links;

  ResumeSection copyWith({
    String? id,
    SectionType? type,
    String? title,
    String? subtitle,
    String? date,
    String? score,
    String? description,
    List<SectionLink>? links,
  }) {
    return ResumeSection(
      id: id ?? this.id,
      type: type ?? this.type,
      title: title ?? this.title,
      subtitle: subtitle ?? this.subtitle,
      date: date ?? this.date,
      score: score ?? this.score,
      description: description ?? this.description,
      links: links ?? List.from(this.links),
    );
  }

  Map<String, dynamic> toMap() => {
    'id': id,
    'type': type.name,
    'title': title,
    'subtitle': subtitle,
    'date': date,
    'score': score,
    'description': description,
    'links': links.map((l) => l.toMap()).toList(),
  };

  factory ResumeSection.fromMap(Map<dynamic, dynamic> map) {
    final typeName = (map['type'] ?? 'custom').toString();
    final type = SectionType.values.firstWhere(
      (v) => v.name == typeName,
      orElse: () => SectionType.custom,
    );
    final rawLinks = map['links'];
    final links = rawLinks is List
        ? rawLinks
              .map((l) => SectionLink.fromMap(l as Map))
              .where((l) => l.label.isNotEmpty || l.url.isNotEmpty)
              .toList()
        : <SectionLink>[];
    return ResumeSection(
      id: (map['id'] ?? DateTime.now().microsecondsSinceEpoch.toString())
          .toString(),
      type: type,
      title: (map['title'] ?? '').toString(),
      subtitle: (map['subtitle'] ?? '').toString(),
      date: (map['date'] ?? '').toString(),
      score: (map['score'] ?? '').toString(),
      description: (map['description'] ?? '').toString(),
      links: links,
    );
  }
}
