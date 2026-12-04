import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../design/app_theme.dart';
import '../../widgets/app_card.dart';

class DocumentItem {
  const DocumentItem({
    required this.title,
    required this.type,
    required this.size,
    required this.url,
  });

  final String title;
  final String type;
  final String size;
  final String url;
}

const demoDocuments = <DocumentItem>[
  DocumentItem(
    title: 'JAMB brochure and subject requirements',
    type: 'PDF',
    size: '2.4 MB',
    url: 'https://myschool.ng/',
  ),
  DocumentItem(
    title: 'WAEC syllabus summary',
    type: 'PDF',
    size: '1.1 MB',
    url: 'https://myschool.ng/',
  ),
  DocumentItem(
    title: 'Post-UTME screening checklist',
    type: 'DOC',
    size: '640 KB',
    url: 'https://myschool.ng/',
  ),
  DocumentItem(
    title: 'Project materials guide',
    type: 'PDF',
    size: '3.0 MB',
    url: 'https://myschool.ng/',
  ),
];

class DocumentsScreen extends StatelessWidget {
  const DocumentsScreen({super.key});

  Future<void> _open(BuildContext context, DocumentItem item) async {
    final opened = await launchUrl(
      Uri.parse(item.url),
      mode: LaunchMode.externalApplication,
    );
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Could not open the document.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Documents')),
      body: ListView.separated(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
        itemCount: demoDocuments.length,
        separatorBuilder: (_, __) => const SizedBox(height: 10),
        itemBuilder: (context, index) {
          final item = demoDocuments[index];
          return AppCard(
            padding: EdgeInsets.zero,
            onTap: () => _open(context, item),
            child: ListTile(
              leading: Container(
                width: 46,
                height: 46,
                decoration: BoxDecoration(
                  color: item.type == 'PDF'
                      ? AppColors.primarySoft
                      : AppColors.lavender,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(
                  item.type == 'PDF'
                      ? Icons.picture_as_pdf_outlined
                      : Icons.description_outlined,
                  color:
                      item.type == 'PDF' ? AppColors.primary : AppColors.indigo,
                ),
              ),
              title: Text(item.title),
              subtitle: Text('${item.type} - ${item.size}'),
              trailing: const Icon(Icons.download_outlined),
            ),
          );
        },
      ),
    );
  }
}
