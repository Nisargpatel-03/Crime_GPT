import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import '../../../core/theme/theme.dart';
import '../domain/case_model.dart';
import 'cases_provider.dart';
import '../../../core/services/providers.dart';

class CaseDetailsScreen extends ConsumerStatefulWidget {
  final String caseId;
  const CaseDetailsScreen({super.key, required this.caseId});

  @override
  ConsumerState<CaseDetailsScreen> createState() => _CaseDetailsScreenState();
}

class _CaseDetailsScreenState extends ConsumerState<CaseDetailsScreen> {
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    // Guarantee that selected id is cached
    Future.microtask(() {
      ref.read(selectedCaseIdProvider.notifier).state = widget.caseId;
    });
  }

  void _runAiAnalysis(CaseModel caseModel) async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final gemini = ref.read(geminiServiceProvider);
      final analysisResult = await gemini.analyzeCrimeReport(
        caseModel.description,
      );

      final updatedCase = caseModel.copyWith(
        aiAnalysis: analysisResult,
        summary: analysisResult.executiveSummary,
      );

      final repo = ref.read(casesRepositoryProvider);
      await repo.updateCase(updatedCase);

      ref.invalidate(rawCasesStreamProvider); // Refresh lists

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('AI Analysis generated successfully.'),
            backgroundColor: AppColors.closedStatus,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Failed to generate AI analysis: $e'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isAnalyzing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final caseAsync = ref.watch(selectedCaseProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    final cardBg = isDark ? AppColors.darkCard : Colors.white;
    final textColor = isDark ? AppColors.textWhite : AppColors.darkBlueText;
    final subColor = isDark ? AppColors.textLight : AppColors.textDark;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Scaffold(
      backgroundColor: isDark ? AppColors.darkBg : AppColors.lightBg,
      appBar: AppBar(
        title: Text(widget.caseId),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          caseAsync.when(
            data: (c) => c != null
                ? Padding(
                    padding: const EdgeInsets.only(right: 16.0),
                    child: OutlinedButton.icon(
                      onPressed: () {
                        context.push('/cases/edit/${c.caseId}');
                      },
                      icon: const Icon(Icons.edit_outlined, size: 16),
                      label: const Text('Edit Case'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryTeal,
                        side: BorderSide(
                          color: AppColors.primaryTeal.withOpacity(0.5),
                        ),
                      ),
                    ),
                  )
                : const SizedBox(),
            loading: () => const SizedBox(),
            error: (_, _) => const SizedBox(),
          ),
        ],
      ),
      body: caseAsync.when(
        data: (c) {
          if (c == null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(
                    Icons.error_outline,
                    size: 64,
                    color: Colors.redAccent,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'Case ${widget.caseId} not found in system records.',
                    style: TextStyle(color: textColor, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  ElevatedButton(
                    onPressed: () => context.pop(),
                    child: const Text('Back to Cases'),
                  ),
                ],
              ),
            );
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: isDesktop
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 3,
                        child: _buildLeftColumn(
                          c,
                          cardBg,
                          textColor,
                          subColor,
                          borderColor,
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        flex: 2,
                        child: _buildRightColumn(
                          c,
                          cardBg,
                          textColor,
                          subColor,
                          borderColor,
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _buildLeftColumn(
                        c,
                        cardBg,
                        textColor,
                        subColor,
                        borderColor,
                      ),
                      const SizedBox(height: 24),
                      _buildRightColumn(
                        c,
                        cardBg,
                        textColor,
                        subColor,
                        borderColor,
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

  Widget _buildLeftColumn(
    CaseModel c,
    Color cardBg,
    Color textColor,
    Color subColor,
    Color borderColor,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Case Info Block
        Card(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Case Information',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildInfoGrid(c, textColor, subColor),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Case Description Block
        Card(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Case Description / FIR details',
                  style: TextStyle(
                    color: textColor,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                Text(
                  c.description,
                  style: TextStyle(color: textColor, fontSize: 14, height: 1.5),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 20),

        // Evidence Attachments Preview
        Card(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Evidence Attachments (3)',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    TextButton(
                      onPressed: () => context.go('/evidence'),
                      child: const Text(
                        'View All',
                        style: TextStyle(fontSize: 13),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                // Horizontal list of mock evidence attachments matching the screenshot style
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      _buildEvidenceThumbnail(
                        'screenshot_1.png',
                        '1.2 MB',
                        Icons.image_outlined,
                        textColor,
                        subColor,
                        cardBg,
                        borderColor,
                      ),
                      const SizedBox(width: 12),
                      _buildEvidenceThumbnail(
                        'transaction.pdf',
                        '560 KB',
                        Icons.picture_as_pdf_outlined,
                        textColor,
                        subColor,
                        cardBg,
                        borderColor,
                      ),
                      const SizedBox(width: 12),
                      _buildEvidenceThumbnail(
                        'email_phishing.eml',
                        '320 KB',
                        Icons.mail_outline,
                        textColor,
                        subColor,
                        cardBg,
                        borderColor,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildRightColumn(
    CaseModel c,
    Color cardBg,
    Color textColor,
    Color subColor,
    Color borderColor,
  ) {
    final hasAi = c.aiAnalysis != null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // AI analysis status panel
        Card(
          color: cardBg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
            side: BorderSide(color: borderColor),
          ),
          child: Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    const Icon(
                      Icons.psychology,
                      color: AppColors.primaryTeal,
                      size: 28,
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'AI Summarization',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                if (_isAnalyzing) ...[
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.symmetric(vertical: 24.0),
                      child: Column(
                        children: [
                          CircularProgressIndicator(
                            color: AppColors.primaryTeal,
                          ),
                          SizedBox(height: 16),
                          Text(
                            'Generative model processing details...',
                            style: TextStyle(
                              color: AppColors.primaryTeal,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ] else if (!hasAi) ...[
                  Text(
                    'No AI analysis report is linked with this case yet. Click below to summarize and analyze legal sections using Gemini.',
                    style: TextStyle(
                      color: subColor,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton.icon(
                      onPressed: () => _runAiAnalysis(c),
                      icon: const Icon(Icons.bolt),
                      label: const Text('Run Gemini AI Analysis'),
                    ),
                  ),
                ] else ...[
                  Text(
                    c.aiAnalysis!.executiveSummary,
                    style: TextStyle(
                      color: textColor,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Key findings summary block
                  Text(
                    'Key Findings (${c.aiAnalysis!.keyFindings.length}):',
                    style: TextStyle(
                      color: textColor,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 6),
                  for (final finding in c.aiAnalysis!.keyFindings.take(2))
                    Padding(
                      padding: const EdgeInsets.only(bottom: 4.0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Icon(
                            Icons.arrow_right,
                            color: AppColors.primaryTeal,
                            size: 16,
                          ),
                          Expanded(
                            child: Text(
                              finding,
                              style: TextStyle(color: subColor, fontSize: 12),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 20),

                  // Navigate to deep tools button
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed: () {
                        // Redirect to AI Analysis workspace with this case active
                        context.go('/ai-analysis');
                      },
                      icon: const Icon(Icons.troubleshoot, size: 16),
                      label: const Text('Open Legal Intelligence Workspace'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.primaryTeal,
                        side: const BorderSide(color: AppColors.primaryTeal),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoGrid(CaseModel c, Color textColor, Color subColor) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double cellWidth = constraints.maxWidth / 2;
        return Wrap(
          runSpacing: 16,
          children: [
            _buildGridCell('Case ID', c.caseId, cellWidth, textColor, subColor),
            _buildGridCell(
              'Crime Type',
              c.crimeType,
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Priority Level',
              c.priority.displayName,
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Investigation Status',
              c.status.displayName,
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Date of Incident',
              DateFormat('dd MMM yyyy').format(c.incidentDate),
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Filing Date',
              DateFormat('dd MMM yyyy, hh:mm a').format(c.createdAt),
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Incident Location',
              c.location,
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Victim Name',
              c.victim,
              cellWidth,
              textColor,
              subColor,
            ),
            _buildGridCell(
              'Suspect Name',
              c.suspect,
              cellWidth,
              textColor,
              subColor,
            ),
          ],
        );
      },
    );
  }

  Widget _buildGridCell(
    String label,
    String value,
    double width,
    Color textColor,
    Color subColor,
  ) {
    return Container(
      width: width,
      padding: const EdgeInsets.only(right: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label.toUpperCase(),
            style: TextStyle(
              color: subColor,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: TextStyle(
              color: textColor,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEvidenceThumbnail(
    String filename,
    String size,
    IconData icon,
    Color textColor,
    Color subColor,
    Color cardBg,
    Color borderColor,
  ) {
    return Container(
      width: 180,
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: borderColor),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.primaryTeal, size: 28),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  filename,
                  style: TextStyle(
                    color: textColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 2),
                Text(size, style: TextStyle(color: subColor, fontSize: 10)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
