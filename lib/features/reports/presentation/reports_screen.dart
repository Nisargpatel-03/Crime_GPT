import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../cases/presentation/cases_provider.dart';
import '../../cases/domain/case_model.dart';
import '../../../core/services/providers.dart';

class ReportsScreen extends ConsumerStatefulWidget {
  const ReportsScreen({super.key});

  @override
  ConsumerState<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends ConsumerState<ReportsScreen> {
  bool _isGenerating = false;

  void _generatePdf(CaseModel caseModel, String type) async {
    setState(() {
      _isGenerating = true;
    });

    try {
      final pdfService = ref.read(pdfReportServiceProvider);
      await pdfService.printReport(caseModel, type);
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to compile PDF: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isGenerating = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final rawCasesAsync = ref.watch(rawCasesStreamProvider);
    final selectedId = ref.watch(selectedCaseIdProvider);
    final selectedCaseAsync = ref.watch(selectedCaseProvider);

    final isDark = Theme.of(context).brightness == Brightness.dark;
    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      body: rawCasesAsync.when(
        data: (cases) {
          if (cases.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.analytics_outlined, color: subColor, size: 64),
                    const SizedBox(height: 16),
                    Text(
                      'No cases available for reporting',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Register a case and generate AI analysis before compiling reports.',
                      style: TextStyle(color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
            );
          }

          // Default case selection
          if (selectedId == null && cases.isNotEmpty) {
            Future.microtask(() {
              ref.read(selectedCaseIdProvider.notifier).state =
                  cases.first.caseId;
            });
          }

          final activeCase = selectedCaseAsync.value;

          return Padding(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Header Row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Reports Center',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Compile and export legal-grade case PDFs',
                          style: TextStyle(color: subColor, fontSize: 14),
                        ),
                      ],
                    ),

                    // Dropdown Case Selector
                    if (activeCase != null)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: borderColor),
                        ),
                        child: DropdownButton<String>(
                          value: activeCase.caseId,
                          dropdownColor: cardBg,
                          underline: const SizedBox(),
                          icon: const Icon(
                            Icons.arrow_drop_down,
                            color: AppColors.primaryTeal,
                          ),
                          style: TextStyle(
                            color: textColor,
                            fontWeight: FontWeight.bold,
                          ),
                          items: cases.map((c) {
                            return DropdownMenuItem<String>(
                              value: c.caseId,
                              child: Text(c.caseId),
                            );
                          }).toList(),
                          onChanged: (id) {
                            if (id != null) {
                              ref.read(selectedCaseIdProvider.notifier).state =
                                  id;
                            }
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 24),

                if (activeCase == null)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  )
                else ...[
                  // Warning about AI reports (if no AI analysis done yet)
                  if (activeCase.aiAnalysis == null)
                    Container(
                      padding: const EdgeInsets.all(12),
                      margin: const EdgeInsets.only(bottom: 20),
                      decoration: BoxDecoration(
                        color: Colors.amber.withOpacity(0.08),
                        borderRadius: BorderRadius.circular(6),
                        border: Border.all(color: Colors.amber, width: 0.5),
                      ),
                      child: Row(
                        children: [
                          const Icon(
                            Icons.warning_amber_outlined,
                            color: Colors.amber,
                            size: 20,
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'AI ANALYSIS PENDING',
                                  style: TextStyle(
                                    color: Colors.amber,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  'AI Summary and Legal Section listings will be blank in PDF exports. Run "Initialize AI Engine" in AI Analysis first to fill these records.',
                                  style: TextStyle(
                                    color: isDark
                                        ? AppColors.textWhite
                                        : AppColors.textDark,
                                    fontSize: 11,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),

                  // Report types list
                  Expanded(
                    child: ListView(
                      children: [
                        _buildReportTypeCard(
                          title: 'Case Summary Report',
                          description:
                              'Standard report listing the basic details of the case, incident timeline, description, and involved parties.',
                          typeTag: 'Case Summary',
                          activeCase: activeCase,
                          cardBg: cardBg,
                          textColor: textColor,
                          subColor: subColor,
                          borderColor: borderColor,
                        ),
                        const SizedBox(height: 16),
                        _buildReportTypeCard(
                          title: 'Investigation Report',
                          description:
                              'Official law-enforcement report compiling physical spots details, investigator info, and priority assessments.',
                          typeTag: 'Investigation Report',
                          activeCase: activeCase,
                          cardBg: cardBg,
                          textColor: textColor,
                          subColor: subColor,
                          borderColor: borderColor,
                        ),
                        const SizedBox(height: 16),
                        _buildReportTypeCard(
                          title: 'AI Analysis & Intelligence Report',
                          description:
                              'Legal intelligence brief compiling applicable sections of the IPC / BNS, generative summaries, and chronological timeline.',
                          typeTag: 'AI Intelligence Report',
                          activeCase: activeCase,
                          cardBg: cardBg,
                          textColor: textColor,
                          subColor: subColor,
                          borderColor: borderColor,
                        ),
                      ],
                    ),
                  ),
                ],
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

  Widget _buildReportTypeCard({
    required String title,
    required String description,
    required String typeTag,
    required CaseModel activeCase,
    required Color cardBg,
    required Color textColor,
    required Color subColor,
    required Color borderColor,
  }) {
    return Card(
      color: cardBg,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: borderColor),
      ),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Row(
          children: [
            // Icon
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: AppColors.primaryTeal.withOpacity(0.12),
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Icon(
                Icons.picture_as_pdf,
                color: AppColors.primaryTeal,
                size: 36,
              ),
            ),
            const SizedBox(width: 20),

            // Content
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    description,
                    style: TextStyle(
                      color: subColor,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Compiled for Case ID: ${activeCase.caseId}',
                    style: const TextStyle(
                      color: AppColors.primaryTeal,
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),

            // Trigger Button
            ElevatedButton.icon(
              onPressed: _isGenerating
                  ? null
                  : () => _generatePdf(activeCase, typeTag),
              icon: const Icon(Icons.download, size: 16),
              label: const Text('Download PDF'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryTeal,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
