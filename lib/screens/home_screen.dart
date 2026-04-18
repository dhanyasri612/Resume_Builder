import 'dart:typed_data';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/resume_section.dart';
import '../widgets/section_card.dart';
import '../widgets/section_editor_sheet.dart';
import 'preview_screen.dart';

class _ProfileLinkInput {
  _ProfileLinkInput({String label = '', String url = ''})
    : labelController = TextEditingController(text: label),
      urlController = TextEditingController(text: url);

  final TextEditingController labelController;
  final TextEditingController urlController;

  String get label => labelController.text.trim();
  String get url => urlController.text.trim();

  Map<String, String> toMap() {
    return {'label': label, 'url': url};
  }

  void dispose() {
    labelController.dispose();
    urlController.dispose();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.onLogout,
    required this.userEmail,
    this.displayName,
  });

  final VoidCallback onLogout;
  final String userEmail;
  final String? displayName;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ImagePicker _picker = ImagePicker();
  final TextEditingController _nameController = TextEditingController(
    text: 'DHANYASRI K',
  );
  final TextEditingController _headlineController = TextEditingController(
    text:
        'Aspiring Full Stack Developer skilled in React.js, JavaScript, and backend technologies like Node.js and Django. Experienced in building responsive web applications with REST API integration and clean UI design through academic and personal projects. Seeking an opportunity to apply my skills, learn from experienced teams, and contribute to real-world development.',
  );
  final TextEditingController _emailController = TextEditingController(
    text: 'dhanyasrikalisamy@gmail.com',
  );
  final TextEditingController _phoneController = TextEditingController(
    text: '+91 88259 38529',
  );
  final List<_ProfileLinkInput> _profileLinks = [
    _ProfileLinkInput(label: 'GitHub', url: 'https://github.com/your-profile'),
    _ProfileLinkInput(
      label: 'LinkedIn',
      url: 'https://linkedin.com/in/your-profile',
    ),
    _ProfileLinkInput(label: 'LeetCode', url: 'https://leetcode.com/your-id'),
    _ProfileLinkInput(
      label: 'HackerRank',
      url: 'https://hackerrank.com/your-id',
    ),
  ];
  final TextEditingController _resumeTitleController = TextEditingController(
    text: 'Dhanyasri Resume',
  );
  final TextEditingController _photoUrlController = TextEditingController();
  Uint8List? _selectedPhotoBytes;
  String? _selectedPhotoName;
  List<Map<String, dynamic>> _history = [];

  final List<ResumeSection> _sections = [
    ResumeSection(
      id: 'education-1',
      type: SectionType.education,
      title: 'KPR Institute of Engineering and Technology, Coimbatore',
      subtitle: 'B.E. Computer Science and Engineering (AI and ML)',
      date: '2023–2027',
      score: 'CGPA: 8.7725',
      description: '',
    ),
    ResumeSection(
      id: 'education-2',
      type: SectionType.education,
      title: 'Literacy Mission Matriculation Higher Secondary School',
      subtitle: 'HSC: 94.16%\nSSLC: 94.16%',
      date: '2022–2023\n2020–2021',
      score: '',
      description: '',
    ),
    ResumeSection(
      id: 'skills-1',
      type: SectionType.skills,
      title: 'Skills',
      description:
          'Languages: JavaScript (ES6+), Python, Java, SQL\n'
          'Frontend: React.js, Next.js, Bootstrap 5, Recharts\n'
          'Backend: Node.js, Django, Flask, REST APIs\n'
          'Tools: Git, GitHub, VS Code, Figma\n'
          'Other: Machine Learning fundamentals, CNN, TensorFlow',
    ),
    ResumeSection(
      id: 'experience-1',
      type: SectionType.experience,
      title: 'Nitroware Technologies Pvt Ltd. – Machine Learning Intern',
      date: 'Jan 2025–Feb 2025',
      description:
          '- Developed a responsive web interface for medical image classification and integrated CNN model predictions into an interactive application.\n'
          '- Collaborated on REST API communication and improved workflow efficiency.\n'
          '- Documented deployment process.',
      links: [
        SectionLink(label: 'Project', url: 'https://github.com/your-project'),
      ],
    ),
    ResumeSection(
      id: 'projects-1',
      type: SectionType.projects,
      title: 'Intelligent Room Booking System',
      description:
          'Engineered a conflict-free backend scheduling system using interval overlap detection to prevent double bookings.\n'
          'Implemented smart room allocation based on capacity and priority with JWT authentication and SQL transaction handling.',
      links: [
        SectionLink(label: 'GitHub', url: 'https://github.com/your-project-1'),
      ],
    ),
    ResumeSection(
      id: 'projects-2',
      type: SectionType.projects,
      title: 'Weather Checker App (Full Stack)',
      description:
          'Built a responsive weather dashboard using React.js and Django REST APIs. Implemented reusable components and integrated Open-Meteo API with Recharts visualization.',
      links: [
        SectionLink(label: 'Frontend', url: 'https://github.com/your-frontend'),
        SectionLink(label: 'Backend', url: 'https://github.com/your-backend'),
      ],
    ),
    ResumeSection(
      id: 'projects-3',
      type: SectionType.projects,
      title: 'BlogSpace App',
      description:
          'Developed a blog platform with authentication, protected routes, and CRUD operations.',
      links: [
        SectionLink(label: 'Live', url: 'https://your-live-app.example.com'),
      ],
    ),
    ResumeSection(
      id: 'projects-4',
      type: SectionType.projects,
      title: 'Brain Tumor Detection (AI Integration)',
      description:
          'Built a CNN model for MRI classification and integrated predictions into a web interface.',
      links: [
        SectionLink(label: 'GitHub', url: 'https://github.com/your-project-4'),
      ],
    ),
    ResumeSection(
      id: 'publication-1',
      type: SectionType.publication,
      title: 'Self-Adaptive Vision-Based Smart Parking System',
      subtitle:
          'Accepted for presentation at Engineering Advance Conference, 29–30 December 2025.',
      score: '(To be published)',
      description: '',
    ),
    ResumeSection(
      id: 'certification-1',
      type: SectionType.certification,
      title: 'HackerRank – Frontend Developer (React)',
      date: '(Jan 2026)',
      description: '',
    ),
    ResumeSection(
      id: 'certification-2',
      type: SectionType.certification,
      title: 'NPTEL – Introduction to LLM',
      date: '(Jul-Oct 2025)',
      description: '',
    ),
    ResumeSection(
      id: 'certification-3',
      type: SectionType.certification,
      title: 'Infosys Springboard – AI Primer; Generative AI',
      date: '(Jun 2025)',
      description: '',
    ),
    ResumeSection(
      id: 'certification-4',
      type: SectionType.certification,
      title: 'IIT Bombay Spoken Tutorial – C; Java',
      date: '(May 2025)',
      description: '',
    ),
    ResumeSection(
      id: 'certification-5',
      type: SectionType.certification,
      title: 'HackerRank – Problem Solving (Basic), SQL (Basic)',
      date: '(Mar 2025)',
      description: '',
    ),
    ResumeSection(
      id: 'certification-6',
      type: SectionType.certification,
      title: 'NPTEL – Data Analytics with Python',
      date: '(Jan-Apr 2024)',
      description: '',
    ),
  ];

  @override
  void initState() {
    super.initState();
    if (widget.userEmail.trim().isNotEmpty) {
      _emailController.text = widget.userEmail.trim();
    }
    final name = widget.displayName?.trim() ?? '';
    if (name.isNotEmpty && _nameController.text.trim() == 'YOUR NAME') {
      _nameController.text = name;
    }
    _loadHistory();
  }

  String get _historyKey {
    final email = widget.userEmail.trim().toLowerCase();
    if (email.isEmpty) {
      return 'resume_history_guest';
    }
    return 'resume_history_${email.replaceAll(RegExp(r'[^a-z0-9@._-]'), '_')}';
  }

  Future<void> _loadHistory() async {
    final prefs = await SharedPreferences.getInstance();
    String? raw = prefs.getString(_historyKey);

    // Migrate guest history to signed-in user if current key has no data.
    if ((raw == null || raw.isEmpty) && widget.userEmail.trim().isNotEmpty) {
      raw = prefs.getString('resume_history_guest');
      if (raw != null && raw.isNotEmpty) {
        await prefs.setString(_historyKey, raw);
      }
    }

    if (!mounted) {
      return;
    }
    if (raw == null || raw.isEmpty) {
      setState(() {
        _history = [];
      });
      return;
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      setState(() {
        _history = decoded
            .map((item) => Map<String, dynamic>.from(item as Map))
            .toList();
      });
    } catch (_) {
      setState(() {
        _history = [];
      });
    }
  }

  Future<void> _saveHistory() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_historyKey, jsonEncode(_history));
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not save history right now.')),
      );
    }
  }

  Future<void> _saveCurrentResumeToHistory() async {
    final profileLinks = _profileLinks
        .map((link) => link.toMap())
        .where((link) => link['label']!.isNotEmpty || link['url']!.isNotEmpty)
        .toList();

    String valueByLabel(String value) {
      final match = profileLinks.firstWhere(
        (item) => item['label']?.toLowerCase() == value.toLowerCase(),
        orElse: () => {'url': ''},
      );
      return (match['url'] ?? '').trim();
    }

    final snapshot = <String, dynamic>{
      'createdAt': DateTime.now().toIso8601String(),
      'resumeTitle': _resumeTitleController.text.trim().isEmpty
          ? 'My Resume'
          : _resumeTitleController.text.trim(),
      'name': _nameController.text.trim(),
      'headline': _headlineController.text.trim(),
      'email': _emailController.text.trim(),
      'phone': _phoneController.text.trim(),
      'profileLinks': profileLinks,
      'githubUrl': valueByLabel('GitHub'),
      'linkedinUrl': valueByLabel('LinkedIn'),
      'portfolioUrl': valueByLabel('Portfolio'),
      'photoUrl': _photoUrlController.text.trim(),
      'sections': _sections.map((section) => section.toMap()).toList(),
    };

    setState(() {
      _history.insert(0, snapshot);
      if (_history.length > 20) {
        _history = _history.take(20).toList();
      }
    });
    await _saveHistory();
  }

  List<Map<String, String>> _profileLinksFromHistory(
    Map<String, dynamic> item,
  ) {
    final rawLinks = item['profileLinks'];
    if (rawLinks is List) {
      final parsed = rawLinks
          .map((link) => Map<String, dynamic>.from(link as Map))
          .map(
            (link) => {
              'label': (link['label'] ?? '').toString().trim(),
              'url': (link['url'] ?? '').toString().trim(),
            },
          )
          .where((link) => link['label']!.isNotEmpty || link['url']!.isNotEmpty)
          .toList();
      if (parsed.isNotEmpty) {
        return parsed;
      }
    }

    final legacy = <Map<String, String>>[];
    final github = (item['githubUrl'] ?? '').toString().trim();
    final linkedin = (item['linkedinUrl'] ?? '').toString().trim();
    final portfolio = (item['portfolioUrl'] ?? '').toString().trim();

    if (github.isNotEmpty) {
      legacy.add({'label': 'GitHub', 'url': github});
    }
    if (linkedin.isNotEmpty) {
      legacy.add({'label': 'LinkedIn', 'url': linkedin});
    }
    if (portfolio.isNotEmpty) {
      legacy.add({'label': 'Portfolio', 'url': portfolio});
    }

    if (legacy.isNotEmpty) {
      return legacy;
    }

    return [
      {'label': 'GitHub', 'url': ''},
      {'label': 'LinkedIn', 'url': ''},
      {'label': 'Portfolio', 'url': ''},
    ];
  }

  void _replaceProfileLinks(List<Map<String, String>> links) {
    for (final link in _profileLinks) {
      link.dispose();
    }
    _profileLinks
      ..clear()
      ..addAll(
        links.map(
          (link) => _ProfileLinkInput(
            label: (link['label'] ?? '').trim(),
            url: (link['url'] ?? '').trim(),
          ),
        ),
      );
    if (_profileLinks.isEmpty) {
      _profileLinks.add(_ProfileLinkInput(label: 'Profile'));
    }
  }

  void _restoreFromHistory(Map<String, dynamic> item) {
    final sectionsData = (item['sections'] as List<dynamic>? ?? [])
        .map((e) => Map<String, dynamic>.from(e as Map))
        .toList();

    final restoredSections = sectionsData
        .map((m) => ResumeSection.fromMap(m))
        .toList();

    final restoredProfileLinks = _profileLinksFromHistory(item);

    setState(() {
      _resumeTitleController.text = (item['resumeTitle'] ?? 'My Resume')
          .toString();
      _nameController.text = (item['name'] ?? '').toString();
      _headlineController.text = (item['headline'] ?? '').toString();
      _emailController.text = (item['email'] ?? '').toString();
      _phoneController.text = (item['phone'] ?? '').toString();
      _replaceProfileLinks(restoredProfileLinks);
      _photoUrlController.text = (item['photoUrl'] ?? '').toString();
      _selectedPhotoBytes = null;
      _selectedPhotoName = null;
      _sections
        ..clear()
        ..addAll(restoredSections);
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Resume restored from history.')),
    );
  }

  Future<void> _deleteHistoryItem(int index) async {
    setState(() {
      _history.removeAt(index);
    });
    await _saveHistory();
  }

  Future<void> _showAddSectionSheet() async {
    final result = await showModalBottomSheet<SectionEditorResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => const SectionEditorSheet(),
    );

    if (result == null) {
      return;
    }

    final newSection = ResumeSection(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: result.type,
      title: result.title,
      subtitle: result.subtitle,
      date: result.date,
      score: result.score,
      description: result.description,
      links: result.links,
    );

    setState(() {
      _sections.add(newSection);
    });
  }

  Future<void> _showEditSectionSheet(ResumeSection section) async {
    final result = await showModalBottomSheet<SectionEditorResult>(
      context: context,
      isScrollControlled: true,
      builder: (context) => SectionEditorSheet(initialSection: section),
    );

    if (result == null) {
      return;
    }

    setState(() {
      final index = _sections.indexWhere((item) => item.id == section.id);
      if (index != -1) {
        _sections[index] = section.copyWith(
          type: result.type,
          title: result.title,
          subtitle: result.subtitle,
          date: result.date,
          score: result.score,
          description: result.description,
          links: result.links,
        );
      }
    });
  }

  void _deleteSection(String sectionId) {
    setState(() {
      _sections.removeWhere((section) => section.id == sectionId);
    });
  }

  Future<void> _openPreview() async {
    final profileLinks = _profileLinks
        .map((link) => link.toMap())
        .where((link) => link['url']!.isNotEmpty)
        .toList();

    await _saveCurrentResumeToHistory();
    if (!mounted) {
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ResumePreviewScreen(
          sections: _sections,
          name: _nameController.text.trim(),
          headline: _headlineController.text.trim(),
          email: _emailController.text.trim(),
          phone: _phoneController.text.trim(),
          profileLinks: profileLinks,
          photoUrl: _photoUrlController.text.trim(),
          photoBytes: _selectedPhotoBytes,
        ),
      ),
    );
    await _loadHistory();
  }

  Future<void> _pickLocalPhoto() async {
    try {
      final file = await _picker.pickImage(source: ImageSource.gallery);
      if (file == null) {
        return;
      }

      final bytes = await file.readAsBytes();
      if (!mounted) {
        return;
      }

      setState(() {
        _selectedPhotoBytes = bytes;
        _selectedPhotoName = file.name;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not pick image from device.')),
      );
    }
  }

  void _clearLocalPhoto() {
    setState(() {
      _selectedPhotoBytes = null;
      _selectedPhotoName = null;
    });
  }

  void _addProfileLink() {
    setState(() {
      _profileLinks.add(_ProfileLinkInput(label: 'Profile'));
    });
  }

  void _removeProfileLink(int index) {
    if (_profileLinks.length <= 1) {
      return;
    }
    setState(() {
      final removed = _profileLinks.removeAt(index);
      removed.dispose();
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    _headlineController.dispose();
    _emailController.dispose();
    _phoneController.dispose();
    for (final link in _profileLinks) {
      link.dispose();
    }
    _resumeTitleController.dispose();
    _photoUrlController.dispose();
    super.dispose();
  }

  void _showProfileSheet() {
    showModalBottomSheet<void>(
      context: context,
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircleAvatar(
                radius: 34,
                backgroundColor: const Color(0xFFE2E8F0),
                backgroundImage: _selectedPhotoBytes != null
                    ? MemoryImage(_selectedPhotoBytes!)
                    : null,
                child: _selectedPhotoBytes == null
                    ? Text(
                        (_nameController.text.isNotEmpty
                                ? _nameController.text.trim()[0]
                                : 'U')
                            .toUpperCase(),
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w700,
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: 10),
              Text(
                _nameController.text.trim().isEmpty
                    ? (widget.displayName?.trim().isNotEmpty == true
                          ? widget.displayName!.trim()
                          : 'User')
                    : _nameController.text.trim(),
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                widget.userEmail,
                style: const TextStyle(color: Color(0xFF475569)),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    Navigator.pop(context);
                    widget.onLogout();
                  },
                  icon: const Icon(Icons.logout),
                  label: const Text('Logout'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _onReorder(int oldIndex, int newIndex) {
    setState(() {
      if (newIndex > oldIndex) {
        newIndex -= 1;
      }
      final item = _sections.removeAt(oldIndex);
      _sections.insert(newIndex, item);
    });
  }

  Widget _buildSectionLabel(String text) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8, top: 4),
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
  }

  Widget _buildProfilePanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF0F3D5E), Color(0xFF1A5276)],
              ),
              borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
            ),
            child: Row(
              children: [
                CircleAvatar(
                  radius: 26,
                  backgroundColor: Colors.white24,
                  backgroundImage: _selectedPhotoBytes != null
                      ? MemoryImage(_selectedPhotoBytes!)
                      : null,
                  child: _selectedPhotoBytes == null
                      ? Text(
                          (_nameController.text.isNotEmpty
                                  ? _nameController.text.trim()[0]
                                  : 'U')
                              .toUpperCase(),
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.w700,
                            color: Colors.white,
                          ),
                        )
                      : null,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Profile Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        widget.userEmail.isNotEmpty
                            ? widget.userEmail
                            : 'Fill in your details',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          // Body
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildSectionLabel('RESUME TITLE'),
                TextField(
                  controller: _resumeTitleController,
                  decoration: const InputDecoration(
                    hintText: 'My Resume',
                    prefixIcon: Icon(Icons.title_outlined, size: 20),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSectionLabel('PERSONAL INFO'),
                TextField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Full Name',
                    prefixIcon: Icon(Icons.person_outline, size: 20),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _headlineController,
                  maxLines: 2,
                  decoration: const InputDecoration(
                    labelText: 'Professional Summary',
                    prefixIcon: Icon(Icons.subject_outlined, size: 20),
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Email',
                          prefixIcon: Icon(Icons.email_outlined, size: 20),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: TextField(
                        controller: _phoneController,
                        keyboardType: TextInputType.phone,
                        decoration: const InputDecoration(
                          labelText: 'Phone',
                          prefixIcon: Icon(Icons.call_outlined, size: 20),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(child: _buildSectionLabel('PROFILE LINKS')),
                    TextButton.icon(
                      onPressed: _addProfileLink,
                      icon: const Icon(Icons.add, size: 16),
                      label: const Text('Add Link'),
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
                ...List.generate(_profileLinks.length, (index) {
                  final link = _profileLinks[index];
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        color: const Color(0xFFF8FAFC),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F1FB),
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Center(
                                  child: Text(
                                    '${index + 1}',
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w700,
                                      color: Color(0xFF0F3D5E),
                                    ),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Profile Link',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w600,
                                    fontSize: 13,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                              ),
                              IconButton(
                                onPressed: _profileLinks.length > 1
                                    ? () => _removeProfileLink(index)
                                    : null,
                                tooltip: 'Remove link',
                                icon: Icon(
                                  Icons.remove_circle_outline,
                                  size: 20,
                                  color: _profileLinks.length > 1
                                      ? const Color(0xFFEF4444)
                                      : Colors.grey.shade300,
                                ),
                                padding: EdgeInsets.zero,
                                constraints: const BoxConstraints(
                                  minWidth: 32,
                                  minHeight: 32,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Row(
                            children: [
                              Expanded(
                                flex: 2,
                                child: TextField(
                                  controller: link.labelController,
                                  decoration: const InputDecoration(
                                    labelText: 'Label',
                                    hintText: 'GitHub',
                                    prefixIcon: Icon(
                                      Icons.label_outline,
                                      size: 18,
                                    ),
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
                                  controller: link.urlController,
                                  decoration: const InputDecoration(
                                    labelText: 'URL',
                                    hintText: 'https://...',
                                    prefixIcon: Icon(
                                      Icons.link_outlined,
                                      size: 18,
                                    ),
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 12,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 6),
                _buildSectionLabel('PROFILE PHOTO'),
                if (_selectedPhotoBytes != null) ...[
                  // Photo selected — show preview with Change + Remove
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: const Color(0xFFF8FAFC),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFFE2E8F0)),
                    ),
                    child: Row(
                      children: [
                        // Tappable thumbnail — tap to change
                        GestureDetector(
                          onTap: _pickLocalPhoto,
                          child: Stack(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: Image.memory(
                                  _selectedPhotoBytes!,
                                  width: 64,
                                  height: 64,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned.fill(
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Colors.black26,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.edit_rounded,
                                    size: 20,
                                    color: Colors.white,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _selectedPhotoName ?? 'Photo selected',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 13,
                                  color: Color(0xFF0F172A),
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 6),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _pickLocalPhoto,
                                      icon: const Icon(
                                        Icons.swap_horiz_rounded,
                                        size: 16,
                                      ),
                                      label: const Text('Change'),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: _clearLocalPhoto,
                                      icon: const Icon(
                                        Icons.delete_outline,
                                        size: 16,
                                      ),
                                      label: const Text('Remove'),
                                      style: OutlinedButton.styleFrom(
                                        minimumSize: const Size(0, 36),
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 10,
                                        ),
                                        foregroundColor: const Color(
                                          0xFFEF4444,
                                        ),
                                        side: const BorderSide(
                                          color: Color(0xFFEF4444),
                                        ),
                                        textStyle: const TextStyle(
                                          fontSize: 12,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ] else ...[
                  // No photo — show upload button + URL field
                  OutlinedButton.icon(
                    onPressed: _pickLocalPhoto,
                    icon: const Icon(Icons.upload_file_outlined, size: 18),
                    label: const Text('Upload Photo'),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(double.infinity, 46),
                    ),
                  ),
                  const SizedBox(height: 10),
                  TextField(
                    controller: _photoUrlController,
                    decoration: const InputDecoration(
                      labelText: 'Or paste photo URL',
                      hintText: 'https://example.com/photo.jpg',
                      prefixIcon: Icon(Icons.image_outlined, size: 20),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionsRow() {
    return Row(
      children: [
        Expanded(
          child: ElevatedButton.icon(
            onPressed: _showAddSectionSheet,
            icon: const Icon(Icons.add, size: 18),
            label: const Text('Add Section'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: FilledButton.tonalIcon(
            onPressed: _sections.isEmpty ? null : _openPreview,
            icon: const Icon(Icons.visibility_outlined, size: 18),
            label: const Text('Preview'),
            style: FilledButton.styleFrom(
              minimumSize: const Size.fromHeight(46),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildSectionsPanel() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EDF3)),
        boxShadow: const [
          BoxShadow(
            color: Color(0x0D0F172A),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          // Header
          Container(
            padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
            decoration: const BoxDecoration(
              border: Border(bottom: BorderSide(color: Color(0xFFEEF2F7))),
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Resume Sections',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      SizedBox(height: 2),
                      Text(
                        'Drag to reorder • tap to edit',
                        style: TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFEEF4FB),
                    borderRadius: BorderRadius.circular(99),
                  ),
                  child: Text(
                    '${_sections.length} section${_sections.length == 1 ? '' : 's'}',
                    style: const TextStyle(
                      color: Color(0xFF0F3D5E),
                      fontWeight: FontWeight.w700,
                      fontSize: 13,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: _sections.isEmpty
                ? Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          width: 64,
                          height: 64,
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Icon(
                            Icons.article_outlined,
                            size: 32,
                            color: Color(0xFFCBD5E1),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'No sections yet',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                            color: Color(0xFF334155),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Tap Add Section to get started',
                          style: TextStyle(
                            fontSize: 13,
                            color: Color(0xFF94A3B8),
                          ),
                        ),
                      ],
                    ),
                  )
                : ReorderableListView.builder(
                    padding: const EdgeInsets.symmetric(
                      vertical: 8,
                      horizontal: 4,
                    ),
                    itemCount: _sections.length,
                    onReorder: _onReorder,
                    buildDefaultDragHandles: false,
                    itemBuilder: (context, index) {
                      final section = _sections[index];
                      return SectionCard(
                        key: ValueKey(section.id),
                        section: section,
                        onEdit: () => _showEditSectionSheet(section),
                        onDelete: () => _deleteSection(section.id),
                        dragHandle: ReorderableDragStartListener(
                          index: index,
                          child: const Padding(
                            padding: EdgeInsets.all(8),
                            child: Icon(
                              Icons.drag_indicator_rounded,
                              color: Color(0xFFCBD5E1),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          // Actions
          Container(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: Color(0xFFEEF2F7))),
            ),
            child: _buildActionsRow(),
          ),
          // History
          if (_history.isNotEmpty) ...[
            Container(
              padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
              decoration: const BoxDecoration(
                color: Color(0xFFFAFBFC),
                border: Border(top: BorderSide(color: Color(0xFFEEF2F7))),
                borderRadius: BorderRadius.vertical(
                  bottom: Radius.circular(20),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.history_rounded,
                        size: 16,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 6),
                      const Text(
                        'Saved History',
                        style: TextStyle(
                          fontWeight: FontWeight.w700,
                          fontSize: 13,
                          color: Color(0xFF334155),
                        ),
                      ),
                      const Spacer(),
                      Text(
                        '${_history.length} saved',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  SizedBox(
                    height: 160,
                    child: ListView.builder(
                      itemCount: _history.length,
                      itemBuilder: (context, index) {
                        final item = _history[index];
                        final createdAt = DateTime.tryParse(
                          (item['createdAt'] ?? '').toString(),
                        );
                        final subtitle = createdAt != null
                            ? '${createdAt.toLocal().day}/${createdAt.toLocal().month}/${createdAt.toLocal().year}  ${createdAt.toLocal().hour.toString().padLeft(2, '0')}:${createdAt.toLocal().minute.toString().padLeft(2, '0')}'
                            : 'Saved entry';
                        return Container(
                          margin: const EdgeInsets.only(bottom: 6),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10),
                            border: Border.all(color: const Color(0xFFE8EDF3)),
                          ),
                          child: ListTile(
                            dense: true,
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 2,
                            ),
                            leading: Container(
                              width: 32,
                              height: 32,
                              decoration: BoxDecoration(
                                color: const Color(0xFFEEF4FB),
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: const Icon(
                                Icons.description_outlined,
                                size: 16,
                                color: Color(0xFF0F3D5E),
                              ),
                            ),
                            title: Text(
                              (item['resumeTitle'] ?? 'My Resume').toString(),
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                            subtitle: Text(
                              subtitle,
                              style: const TextStyle(fontSize: 11),
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  tooltip: 'Restore',
                                  onPressed: () => _restoreFromHistory(item),
                                  icon: const Icon(
                                    Icons.restore_rounded,
                                    size: 18,
                                    color: Color(0xFF0F3D5E),
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                ),
                                IconButton(
                                  tooltip: 'Delete',
                                  onPressed: () => _deleteHistoryItem(index),
                                  icon: const Icon(
                                    Icons.delete_outline,
                                    size: 18,
                                    color: Color(0xFFEF4444),
                                  ),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(
                                    minWidth: 32,
                                    minHeight: 32,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Resume Builder'),
        actions: [
          InkWell(
            onTap: _showProfileSheet,
            borderRadius: BorderRadius.circular(99),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircleAvatar(
                    radius: 17,
                    backgroundColor: const Color(0xFF0F3D5E),
                    backgroundImage: _selectedPhotoBytes != null
                        ? MemoryImage(_selectedPhotoBytes!)
                        : null,
                    child: _selectedPhotoBytes == null
                        ? Text(
                            (_nameController.text.isNotEmpty
                                    ? _nameController.text.trim()[0]
                                    : 'U')
                                .toUpperCase(),
                            style: const TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _nameController.text.trim().isEmpty
                            ? 'User'
                            : _nameController.text.trim(),
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                          color: Color(0xFF1E293B),
                        ),
                      ),
                      if (widget.userEmail.isNotEmpty)
                        Text(
                          widget.userEmail,
                          style: const TextStyle(
                            fontSize: 11,
                            color: Color(0xFF64748B),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.keyboard_arrow_down_rounded,
                    size: 18,
                    color: Color(0xFF64748B),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF5F8FD), Color(0xFFEDF2F8), Color(0xFFF4F7FB)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isWide = constraints.maxWidth > 900;

              if (isWide) {
                // Wide layout: side-by-side panels
                return Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Left: Profile panel (scrollable)
                    SizedBox(
                      width: (constraints.maxWidth * 0.42).clamp(340.0, 480.0),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.fromLTRB(20, 20, 10, 24),
                        child: _buildProfilePanel(),
                      ),
                    ),
                    // Right: Sections panel (fills height)
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(10, 20, 20, 24),
                        child: _buildSectionsPanel(),
                      ),
                    ),
                  ],
                );
              }

              // Narrow layout: stacked, fully scrollable
              return SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  children: [
                    _buildProfilePanel(),
                    const SizedBox(height: 16),
                    // Sections panel without Expanded (fixed height for list)
                    Container(
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: const Color(0xFFE8EDF3)),
                        boxShadow: const [
                          BoxShadow(
                            color: Color(0x0D0F172A),
                            blurRadius: 24,
                            offset: Offset(0, 8),
                          ),
                        ],
                      ),
                      child: Column(
                        children: [
                          // Header
                          Container(
                            padding: const EdgeInsets.fromLTRB(20, 16, 16, 14),
                            decoration: const BoxDecoration(
                              border: Border(
                                bottom: BorderSide(color: Color(0xFFEEF2F7)),
                              ),
                            ),
                            child: Row(
                              children: [
                                const Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        'Resume Sections',
                                        style: TextStyle(
                                          fontSize: 18,
                                          fontWeight: FontWeight.w700,
                                          color: Color(0xFF0F172A),
                                        ),
                                      ),
                                      SizedBox(height: 2),
                                      Text(
                                        'Drag to reorder • tap to edit',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 6,
                                  ),
                                  decoration: BoxDecoration(
                                    color: const Color(0xFFEEF4FB),
                                    borderRadius: BorderRadius.circular(99),
                                  ),
                                  child: Text(
                                    '${_sections.length} section${_sections.length == 1 ? '' : 's'}',
                                    style: const TextStyle(
                                      color: Color(0xFF0F3D5E),
                                      fontWeight: FontWeight.w700,
                                      fontSize: 13,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Section list (not scrollable, shows all)
                          if (_sections.isEmpty)
                            Padding(
                              padding: const EdgeInsets.symmetric(vertical: 40),
                              child: Column(
                                children: [
                                  Container(
                                    width: 64,
                                    height: 64,
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFF1F5F9),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: const Icon(
                                      Icons.article_outlined,
                                      size: 32,
                                      color: Color(0xFFCBD5E1),
                                    ),
                                  ),
                                  const SizedBox(height: 14),
                                  const Text(
                                    'No sections yet',
                                    style: TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 16,
                                      color: Color(0xFF334155),
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  const Text(
                                    'Tap Add Section to get started',
                                    style: TextStyle(
                                      fontSize: 13,
                                      color: Color(0xFF94A3B8),
                                    ),
                                  ),
                                ],
                              ),
                            )
                          else
                            Column(
                              children: List.generate(_sections.length, (
                                index,
                              ) {
                                final section = _sections[index];
                                return SectionCard(
                                  key: ValueKey(section.id),
                                  section: section,
                                  onEdit: () => _showEditSectionSheet(section),
                                  onDelete: () => _deleteSection(section.id),
                                  dragHandle: const SizedBox.shrink(),
                                );
                              }),
                            ),
                          // Actions
                          Container(
                            padding: const EdgeInsets.fromLTRB(16, 10, 16, 16),
                            decoration: const BoxDecoration(
                              border: Border(
                                top: BorderSide(color: Color(0xFFEEF2F7)),
                              ),
                            ),
                            child: _buildActionsRow(),
                          ),
                          // History
                          if (_history.isNotEmpty) ...[
                            Container(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                12,
                                16,
                                16,
                              ),
                              decoration: const BoxDecoration(
                                color: Color(0xFFFAFBFC),
                                border: Border(
                                  top: BorderSide(color: Color(0xFFEEF2F7)),
                                ),
                                borderRadius: BorderRadius.vertical(
                                  bottom: Radius.circular(20),
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      const Icon(
                                        Icons.history_rounded,
                                        size: 16,
                                        color: Color(0xFF64748B),
                                      ),
                                      const SizedBox(width: 6),
                                      const Text(
                                        'Saved History',
                                        style: TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 13,
                                          color: Color(0xFF334155),
                                        ),
                                      ),
                                      const Spacer(),
                                      Text(
                                        '${_history.length} saved',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Color(0xFF94A3B8),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 8),
                                  ...List.generate(_history.length, (index) {
                                    final item = _history[index];
                                    final createdAt = DateTime.tryParse(
                                      (item['createdAt'] ?? '').toString(),
                                    );
                                    final subtitle = createdAt != null
                                        ? '${createdAt.toLocal().day}/${createdAt.toLocal().month}/${createdAt.toLocal().year}  ${createdAt.toLocal().hour.toString().padLeft(2, '0')}:${createdAt.toLocal().minute.toString().padLeft(2, '0')}'
                                        : 'Saved entry';
                                    return Container(
                                      margin: const EdgeInsets.only(bottom: 6),
                                      decoration: BoxDecoration(
                                        color: Colors.white,
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(
                                          color: const Color(0xFFE8EDF3),
                                        ),
                                      ),
                                      child: ListTile(
                                        dense: true,
                                        contentPadding:
                                            const EdgeInsets.symmetric(
                                              horizontal: 12,
                                              vertical: 2,
                                            ),
                                        leading: Container(
                                          width: 32,
                                          height: 32,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFEEF4FB),
                                            borderRadius: BorderRadius.circular(
                                              8,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.description_outlined,
                                            size: 16,
                                            color: Color(0xFF0F3D5E),
                                          ),
                                        ),
                                        title: Text(
                                          (item['resumeTitle'] ?? 'My Resume')
                                              .toString(),
                                          style: const TextStyle(
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        subtitle: Text(
                                          subtitle,
                                          style: const TextStyle(fontSize: 11),
                                        ),
                                        trailing: Row(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            IconButton(
                                              tooltip: 'Restore',
                                              onPressed: () =>
                                                  _restoreFromHistory(item),
                                              icon: const Icon(
                                                Icons.restore_rounded,
                                                size: 18,
                                                color: Color(0xFF0F3D5E),
                                              ),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                minWidth: 32,
                                                minHeight: 32,
                                              ),
                                            ),
                                            IconButton(
                                              tooltip: 'Delete',
                                              onPressed: () =>
                                                  _deleteHistoryItem(index),
                                              icon: const Icon(
                                                Icons.delete_outline,
                                                size: 18,
                                                color: Color(0xFFEF4444),
                                              ),
                                              padding: EdgeInsets.zero,
                                              constraints: const BoxConstraints(
                                                minWidth: 32,
                                                minHeight: 32,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
