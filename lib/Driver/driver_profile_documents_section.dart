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

  static const primary = Color(0xFF2563EB);
  static const dark = Color(0xFF334155);

  void _showDocumentPreview(
    BuildContext context, {
    required String title,
    required String imageUrl,
  }) {
    showDialog(
      context: context,
      builder: (_) {
        return Dialog(
          insetPadding: const EdgeInsets.all(12),
          backgroundColor: Colors.black,
          child: Stack(
            children: [
              InteractiveViewer(
                minScale: 0.5,
                maxScale: 4,
                child: Center(
                  child: Image.network(
                    imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (_, __, ___) {
                      return const Center(
                        child: Text(
                          'Failed to load image',
                          style: TextStyle(color: Colors.white),
                        ),
                      );
                    },
                  ),
                ),
              ),

              Positioned(
                top: 16,
                left: 16,
                right: 16,
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(Icons.close, color: Colors.white),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final hasImage = currentUrl.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                currentTitle,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: dark,
                ),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: 10,
                vertical: 4,
              ),
              decoration: BoxDecoration(
                color: hasImage
                    ? Colors.green.withOpacity(0.15)
                    : Colors.grey.withOpacity(0.15),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(
                hasImage ? 'Uploaded' : 'Empty',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  color: hasImage ? Colors.green : Colors.grey,
                ),
              ),
            ),
          ],
        ),

        const SizedBox(height: 14),

        Row(
          children: [
            _navButton(Icons.arrow_back_ios_new, onPrevious),

            const SizedBox(width: 8),

            Expanded(
              child: GestureDetector(
                onTap: hasImage
                    ? () => _showDocumentPreview(
                          context,
                          title: currentTitle,
                          imageUrl: currentUrl,
                        )
                    : null,
                child: Container(
                  height: 230,
                  decoration: BoxDecoration(
                    color: const Color(0xFFF8FAFC),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: hasImage
                          ? primary.withOpacity(0.4)
                          : Colors.grey.shade300,
                    ),
                  ),
                  child: hasImage
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.network(
                                  currentUrl,
                                  fit: BoxFit.cover,
                                ),
                              ),

                              Positioned(
                                bottom: 10,
                                right: 10,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: Colors.black54,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  child: const Icon(
                                    Icons.zoom_in,
                                    color: Colors.white,
                                    size: 18,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        )
                      : const Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.description_outlined,
                                size: 36,
                                color: Colors.grey,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No document uploaded',
                                style: TextStyle(color: Colors.black54),
                              ),
                            ],
                          ),
                        ),
                ),
              ),
            ),

            const SizedBox(width: 8),

            _navButton(Icons.arrow_forward_ios, onNext),
          ],
        ),

        const SizedBox(height: 14),

        Center(
          child: Text(
            '${selectedDocumentIndex + 1} / $totalDocuments',
            style: const TextStyle(
              fontSize: 13,
              color: Colors.black54,
            ),
          ),
        ),

        const SizedBox(height: 6),

        const Center(
          child: Text(
            'Tap to preview and zoom',
            style: TextStyle(
              fontSize: 12,
              color: Colors.black45,
            ),
          ),
        ),
      ],
    );
  }

  Widget _navButton(IconData icon, VoidCallback onTap) {
    return Container(
      width: 42,
      height: 42,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [
          BoxShadow(
            blurRadius: 6,
            color: Color(0x12000000),
          ),
        ],
      ),
      child: IconButton(
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: dark),
      ),
    );
  }
}