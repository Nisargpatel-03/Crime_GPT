import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../../core/theme/theme.dart';
import '../../cases/presentation/cases_provider.dart';
import '../domain/evidence_model.dart';

// Simple Riverpod StateNotifier to manage evidence list dynamically
class EvidenceNotifier extends StateNotifier<List<EvidenceModel>> {
  EvidenceNotifier() : super([]) {
    _initializeMockEvidence();
  }

  void _initializeMockEvidence() {
    state = [
      EvidenceModel(
        id: 'ev_001',
        caseId: 'CSE-2026-1284',
        fileName: 'screenshot_1.png',
        fileSize: 1258291, // 1.2 MB
        fileType: 'image',
        uploadTime: DateTime(2026, 5, 25, 10, 45),
        url:
            'https://images.unsplash.com/photo-1563986768609-322da13575f3?w=500',
      ),
      EvidenceModel(
        id: 'ev_002',
        caseId: 'CSE-2026-1284',
        fileName: 'transaction.pdf',
        fileSize: 573440, // 560 KB
        fileType: 'pdf',
        uploadTime: DateTime(2026, 5, 25, 10, 48),
        url:
            'https://www.w3.org/WAI/ER/tests/xhtml/testfiles/resources/pdf/dummy.pdf',
      ),
      EvidenceModel(
        id: 'ev_003',
        caseId: 'CSE-2026-1284',
        fileName: 'email_phishing.eml',
        fileSize: 327680, // 320 KB
        fileType: 'email',
        uploadTime: DateTime(2026, 5, 25, 10, 50),
        url: 'https://example.com/email',
      ),
      EvidenceModel(
        id: 'ev_004',
        caseId: 'CSE-2026-1283',
        fileName: 'cctv_driveway.mp4',
        fileSize: 15728640, // 15 MB
        fileType: 'video',
        uploadTime: DateTime(2026, 5, 24, 9, 30),
        url: '',
      ),
    ];
  }

  void addEvidence(EvidenceModel item) {
    state = [...state, item];
  }

  void deleteEvidence(String id) {
    state = state.where((item) => item.id != id).toList();
  }
}

final evidenceProvider =
    StateNotifierProvider<EvidenceNotifier, List<EvidenceModel>>((ref) {
      return EvidenceNotifier();
    });

class EvidenceScreen extends ConsumerStatefulWidget {
  const EvidenceScreen({super.key});

  @override
  ConsumerState<EvidenceScreen> createState() => _EvidenceScreenState();
}

class _EvidenceScreenState extends ConsumerState<EvidenceScreen> {
  String _selectedFilterCaseId = 'ALL';

  void _pickAndUploadFile(String activeCaseId) async {
    if (activeCaseId == 'ALL') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please select a specific case from the dropdown filter before uploading evidence.',
          ),
          backgroundColor: Colors.redAccent,
        ),
      );
      return;
    }

    try {
      final result = await FilePicker.platform.pickFiles(type: FileType.any);

      if (result != null && result.files.single.path != null) {
        final pickedFile = result.files.single;
        final extension = pickedFile.extension?.toLowerCase() ?? '';

        String type = 'other';
        if (['jpg', 'jpeg', 'png', 'gif'].contains(extension)) {
          type = 'image';
        } else if (extension == 'pdf') {
          type = 'pdf';
        } else if (['mp4', 'mov', 'avi'].contains(extension)) {
          type = 'video';
        }

        final newItem = EvidenceModel(
          id: 'ev_${DateTime.now().millisecondsSinceEpoch}',
          caseId: activeCaseId,
          fileName: pickedFile.name,
          fileSize: pickedFile.size,
          fileType: type,
          uploadTime: DateTime.now(),
          url: pickedFile.path!,
        );

        ref.read(evidenceProvider.notifier).addEvidence(newItem);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Evidence "${pickedFile.name}" registered to case $activeCaseId.',
              ),
              backgroundColor: AppColors.closedStatus,
            ),
          );
        }
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Upload failed: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  void _previewEvidence(EvidenceModel item) {
    showDialog(
      context: context,
      builder: (context) {
        final isImage = item.fileType == 'image';
        return AlertDialog(
          backgroundColor: AppColors.darkCard,
          title: Text(
            item.fileName,
            style: const TextStyle(color: AppColors.textWhite, fontSize: 16),
          ),
          content: Container(
            constraints: const BoxConstraints(maxWidth: 500, maxHeight: 400),
            child: isImage
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      item.url,
                      fit: BoxFit.cover,
                      errorBuilder: (context, _, _) {
                        return Container(
                          color: AppColors.darkBg,
                          height: 200,
                          alignment: Alignment.center,
                          child: const Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.broken_image_outlined,
                                color: AppColors.textLight,
                                size: 48,
                              ),
                              SizedBox(height: 8),
                              Text(
                                'No preview available (local file)',
                                style: TextStyle(color: AppColors.textLight),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  )
                : Container(
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: AppColors.darkBg,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          item.fileType == 'pdf'
                              ? Icons.picture_as_pdf
                              : Icons.insert_drive_file,
                          color: AppColors.primaryTeal,
                          size: 64,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'Document type: ${item.fileType.toUpperCase()}',
                          style: const TextStyle(color: AppColors.textWhite),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.sizeFormatted,
                          style: const TextStyle(color: AppColors.textLight),
                        ),
                      ],
                    ),
                  ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text(
                'Close',
                style: TextStyle(color: AppColors.textLight),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(context);
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      'Downloading file "${item.fileName}" to downloads...',
                    ),
                    backgroundColor: AppColors.closedStatus,
                  ),
                );
              },
              icon: const Icon(Icons.download),
              label: const Text('Download File'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final rawCasesAsync = ref.watch(rawCasesStreamProvider);
    final allEvidence = ref.watch(evidenceProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: rawCasesAsync.when(
        data: (cases) {
          // Filter evidence list
          final filteredEvidence = _selectedFilterCaseId == 'ALL'
              ? allEvidence
              : allEvidence
                    .where((ev) => ev.caseId == _selectedFilterCaseId)
                    .toList();

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Evidence Locker',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Manage, verify, and preview case files',
                          style: TextStyle(color: subColor, fontSize: 14),
                        ),
                      ],
                    ),
                    ElevatedButton.icon(
                      onPressed: () =>
                          _pickAndUploadFile(_selectedFilterCaseId),
                      icon: const Icon(Icons.upload),
                      label: const Text('Upload Evidence'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryTeal,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Case Selector Filters
                Row(
                  children: [
                    Text(
                      'FILTER BY CASE FILE:',
                      style: TextStyle(
                        color: subColor,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      decoration: BoxDecoration(
                        color: cardBg,
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: borderColor),
                      ),
                      child: DropdownButton<String>(
                        value: _selectedFilterCaseId,
                        dropdownColor: cardBg,
                        underline: const SizedBox(),
                        icon: const Icon(
                          Icons.arrow_drop_down,
                          color: AppColors.primaryTeal,
                        ),
                        style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                        ),
                        items: [
                          const DropdownMenuItem(
                            value: 'ALL',
                            child: Text('All Case Files'),
                          ),
                          ...cases.map(
                            (c) => DropdownMenuItem(
                              value: c.caseId,
                              child: Text(c.caseId),
                            ),
                          ),
                        ],
                        onChanged: (val) {
                          if (val != null) {
                            setState(() {
                              _selectedFilterCaseId = val;
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                // Evidence Items list / gallery grid
                Expanded(
                  child: filteredEvidence.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                Icons.inventory_2_outlined,
                                color: subColor,
                                size: 64,
                              ),
                              const SizedBox(height: 16),
                              Text(
                                'No attachments inside this locker',
                                style: TextStyle(
                                  color: textColor,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 6),
                              const Text(
                                'Click "Upload Evidence" to register files in the system logs.',
                                style: TextStyle(color: AppColors.textLight),
                              ),
                            ],
                          ),
                        )
                      : GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithMaxCrossAxisExtent(
                                maxCrossAxisExtent: 280,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 16,
                                childAspectRatio: 1.1,
                              ),
                          itemCount: filteredEvidence.length,
                          itemBuilder: (context, index) {
                            final item = filteredEvidence[index];

                            IconData fileIcon =
                                Icons.insert_drive_file_outlined;
                            Color iconColor = AppColors.primaryTeal;

                            if (item.fileType == 'image') {
                              fileIcon = Icons.image_outlined;
                              iconColor = Colors.cyanAccent;
                            } else if (item.fileType == 'pdf') {
                              fileIcon = Icons.picture_as_pdf_outlined;
                              iconColor = Colors.redAccent;
                            } else if (item.fileType == 'video') {
                              fileIcon = Icons.video_collection_outlined;
                              iconColor = Colors.amberAccent;
                            } else if (item.fileType == 'email') {
                              fileIcon = Icons.mail_outline;
                              iconColor = Colors.lightGreenAccent;
                            }

                            return InkWell(
                              onTap: () => _previewEvidence(item),
                              borderRadius: BorderRadius.circular(12),
                              child: Container(
                                padding: const EdgeInsets.all(16),
                                decoration: BoxDecoration(
                                  color: cardBg,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: borderColor),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    // Upper Row: File type icon & delete action
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Icon(
                                          fileIcon,
                                          color: iconColor,
                                          size: 36,
                                        ),
                                        IconButton(
                                          icon: const Icon(
                                            Icons.delete_outline,
                                            size: 18,
                                            color: Colors.redAccent,
                                          ),
                                          onPressed: () {
                                            ref
                                                .read(evidenceProvider.notifier)
                                                .deleteEvidence(item.id);
                                          },
                                        ),
                                      ],
                                    ),
                                    const Spacer(),

                                    // Lower content
                                    Text(
                                      item.fileName,
                                      style: TextStyle(
                                        color: textColor,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 13,
                                      ),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Case: ${item.caseId}',
                                      style: TextStyle(
                                        color: subColor,
                                        fontSize: 11,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item.sizeFormatted,
                                          style: const TextStyle(
                                            color: AppColors.textLight,
                                            fontSize: 10,
                                          ),
                                        ),
                                        Text(
                                          item.uploadTime
                                              .toString()
                                              .split(' ')
                                              .first,
                                          style: const TextStyle(
                                            color: AppColors.textLight,
                                            fontSize: 10,
                                          ),
                                        ),
                                      ],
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
          );
        },
        loading: () => const Center(
          child: CircularProgressIndicator(color: AppColors.primaryTeal),
        ),
        error: (err, _) => Center(
          child: Text(
            'Error: $err',
            style: const TextStyle(color: Colors.redAccent),
          ),
        ),
      ),
    );
  }
}
