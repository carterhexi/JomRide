import 'package:flutter/material.dart';

class DriverProfileDocumentsSection extends StatelessWidget {
  final String currentTitle;
  final String currentUrl;
  final int selectedDocumentIndex;
  final int totalDocuments;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  const DriverProfileDocumentsSection({
    super.key,
    required this.currentTitle,
    required this.currentUrl,
    required this.selectedDocumentIndex,
    required this.totalDocuments,
    required this.onPrevious,
    required this.onNext,
  });

  void _showDocumentPreview(
    BuildContext context, {
    required String title,
    required String imageUrl,
  }) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          insetPadding: const EdgeInsets.all(16),
          child: Container(
            width: double.infinity,
            height: 600,
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: imageUrl.isNotEmpty
                      ? InteractiveViewer(
                          minScale: 0.5,
                          maxScale: 4.0,
                          child: Center(
                            child: Image.network(
                              imageUrl,
                              fit: BoxFit.contain,
                              errorBuilder: (_, __, ___) {
                                return const Center(
                                  child: Text('Failed to load image'),
                                );
                              },
                            ),
                          ),
                        )
                      : const Center(
                          child: Text(
                            'No document uploaded',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          currentTitle,
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            IconButton(
              onPressed: onPrevious,
              icon: const Icon(Icons.arrow_back_ios_new),
            ),
            Expanded(
              child: GestureDetector(
                onTap: currentUrl.isNotEmpty
                    ? () {
                        _showDocumentPreview(
                          context,
                          title: currentTitle,
                          imageUrl: currentUrl,
                        );
                      }
                    : null,
                child: Container(
                  height: 220,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF7F7F7),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: Colors.black12),
                  ),
                  child: currentUrl.isNotEmpty
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(16),
                          child: Image.network(
                            currentUrl,
                            fit: BoxFit.contain,
                            errorBuilder: (_, __, ___) {
                              return const Center(
                                child: Text('Failed to load image'),
                              );
                            },
                          ),
                        )
                      : const Center(
                          child: Text(
                            'No document uploaded',
                            style: TextStyle(color: Colors.black54),
                          ),
                        ),
                ),
              ),
            ),
            IconButton(
              onPressed: onNext,
              icon: const Icon(Icons.arrow_forward_ios),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Center(
          child: Text(
            '${selectedDocumentIndex + 1} / $totalDocuments',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ),
        const SizedBox(height: 8),
        const Center(
          child: Text(
            'Tap the document to preview and zoom',
            style: TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ),
      ],
    );
  }
}