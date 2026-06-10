import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/theme/theme.dart';
import '../../cases/domain/case_model.dart';
import '../../cases/presentation/cases_provider.dart';
import '../../cases/data/cases_repository.dart';
import '../../../core/services/providers.dart';

class AiAnalysisScreen extends ConsumerStatefulWidget {
  const AiAnalysisScreen({super.key});

  @override
  ConsumerState<AiAnalysisScreen> createState() => _AiAnalysisScreenState();
}

class _AiAnalysisScreenState extends ConsumerState<AiAnalysisScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _chatInputController = TextEditingController();
  final _scrollController = ScrollController();

  final List<Map<String, String>> _chatMessages = [];
  bool _isChatLoading = false;
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    _chatInputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _runAiAnalysis(CaseModel c) async {
    setState(() {
      _isAnalyzing = true;
    });

    try {
      final gemini = ref.read(geminiServiceProvider);
      final result = await gemini.analyzeCrimeReport(c.description);
      final updated = c.copyWith(
        aiAnalysis: result,
        summary: result.executiveSummary,
      );

      await ref.read(casesRepositoryProvider).updateCase(updated);
      ref.invalidate(rawCasesStreamProvider); // Refresh

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: const Text('AI Crime analysis compiled successfully.'),
            backgroundColor: AppColors.closedStatus,
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('AI Analysis failed: $e'),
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

  void _sendChatMessage(String message, CaseModel c) async {
    if (message.trim().isEmpty) return;

    setState(() {
      _chatMessages.add({'role': 'user', 'content': message});
      _isChatLoading = true;
    });

    _chatInputController.clear();
    _scrollToBottom();

    try {
      final gemini = ref.read(geminiServiceProvider);
      final history = List<Map<String, String>>.from(
        _chatMessages.sublist(0, _chatMessages.length - 1),
      );

      final reply = await gemini.getChatResponse(
        userMessage: message,
        caseModel: c,
        chatHistory: history,
      );

      if (mounted) {
        setState(() {
          _chatMessages.add({'role': 'assistant', 'content': reply});
          _isChatLoading = false;
        });
        _scrollToBottom();
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _chatMessages.add({
            'role': 'assistant',
            'content': 'Error: Failed to fetch reply from intelligence node.',
          });
          _isChatLoading = false;
        });
        _scrollToBottom();
      }
    }
  }

  void _scrollToBottom() {
    Future.delayed(const Duration(milliseconds: 100), () {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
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
                    Icon(
                      Icons.psychology_alt_outlined,
                      color: subColor,
                      size: 64,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'No cases found in database',
                      style: TextStyle(
                        color: textColor,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Register a case first in the Cases menu before utilizing AI workspace.',
                      style: TextStyle(color: AppColors.textLight),
                    ),
                  ],
                ),
              ),
            );
          }

          // If no case is selected, pick the first one by default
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
                // Title and Dropdown selector row
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Legal Intelligence Workspace',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'AI-Powered Summaries, Timeline, BNS Codes & Assitant Chat',
                          style: TextStyle(color: subColor, fontSize: 14),
                        ),
                      ],
                    ),

                    // Case Selector Dropdown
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
                              child: Text(
                                '${c.caseId} – ${c.title.substring(0, c.title.length < 25 ? c.title.length : 25)}...',
                              ),
                            );
                          }).toList(),
                          onChanged: (id) {
                            if (id != null) {
                              setState(() {
                                _chatMessages
                                    .clear(); // Clear chat when switching cases
                              });
                              ref.read(selectedCaseIdProvider.notifier).state =
                                  id;
                            }
                          },
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                if (activeCase == null)
                  const Expanded(
                    child: Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primaryTeal,
                      ),
                    ),
                  )
                else if (activeCase.aiAnalysis == null)
                  Expanded(
                    child: Center(
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 500),
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(color: borderColor),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.psychology,
                              color: AppColors.primaryTeal,
                              size: 64,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'Compile Intelligence Analysis',
                              style: TextStyle(
                                color: textColor,
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Text(
                              'Generate automated executive summaries, extract critical entities, identify applicable IPC/BNS sections, and construct timelines from raw complaint file logs.',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                color: subColor,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                            const SizedBox(height: 24),
                            ElevatedButton.icon(
                              onPressed: _isAnalyzing
                                  ? null
                                  : () => _runAiAnalysis(activeCase),
                              icon: const Icon(Icons.bolt),
                              label: const Text('Initialize AI Engine'),
                            ),
                          ],
                        ),
                      ),
                    ),
                  )
                else ...[
                  // Tab Layout bar
                  TabBar(
                    controller: _tabController,
                    labelColor: AppColors.primaryTeal,
                    unselectedLabelColor: subColor,
                    indicatorColor: AppColors.primaryTeal,
                    tabs: const [
                      Tab(
                        text: 'Summary',
                        icon: Icon(Icons.summarize_outlined),
                      ),
                      Tab(text: 'Entities', icon: Icon(Icons.badge_outlined)),
                      Tab(
                        text: 'Legal Intel',
                        icon: Icon(Icons.gavel_outlined),
                      ),
                      Tab(
                        text: 'Timeline',
                        icon: Icon(Icons.timeline_outlined),
                      ),
                      Tab(
                        text: 'AI Assistant',
                        icon: Icon(Icons.chat_outlined),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Tab Views
                  Expanded(
                    child: TabBarView(
                      controller: _tabController,
                      children: [
                        _buildSummaryTab(
                          activeCase.aiAnalysis!,
                          textColor,
                          subColor,
                          cardBg,
                          borderColor,
                        ),
                        _buildEntitiesTab(
                          activeCase.aiAnalysis!,
                          textColor,
                          subColor,
                          cardBg,
                          borderColor,
                        ),
                        _buildLegalTab(
                          activeCase.aiAnalysis!,
                          textColor,
                          subColor,
                          cardBg,
                          borderColor,
                        ),
                        _buildTimelineTab(
                          activeCase.aiAnalysis!,
                          textColor,
                          subColor,
                          cardBg,
                          borderColor,
                        ),
                        _buildAssistantTab(
                          activeCase,
                          textColor,
                          subColor,
                          cardBg,
                          borderColor,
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

  Widget _buildSummaryTab(
    AiAnalysisResult res,
    Color textColor,
    Color subColor,
    Color cardBg,
    Color borderColor,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Executive Summary',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: borderColor),
            ),
            child: Text(
              res.executiveSummary,
              style: TextStyle(color: textColor, fontSize: 14, height: 1.5),
            ),
          ),
          const SizedBox(height: 24),
          Text(
            'Key Findings',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (var i = 0; i < res.keyFindings.length; i++)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 12,
                    backgroundColor: AppColors.primaryTeal.withOpacity(0.12),
                    foregroundColor: AppColors.primaryTeal,
                    child: Text(
                      '${i + 1}',
                      style: const TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      res.keyFindings[i],
                      style: TextStyle(color: textColor, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildEntitiesTab(
    AiAnalysisResult res,
    Color textColor,
    Color subColor,
    Color cardBg,
    Color borderColor,
  ) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 260,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 1.8,
      ),
      itemCount: res.entities.length,
      itemBuilder: (context, index) {
        final key = res.entities.keys.elementAt(index);
        final val = res.entities.values.elementAt(index);

        IconData icon = Icons.info_outline;
        if (key.contains('Type')) {
          icon = Icons.category_outlined;
        } else if (key.contains('Location'))
          icon = Icons.location_on_outlined;
        else if (key.contains('Victim'))
          icon = Icons.person_outline;
        else if (key.contains('Suspect'))
          icon = Icons.person_search_outlined;
        else if (key.contains('Evidence'))
          icon = Icons.attachment_outlined;
        else if (key.contains('Date'))
          icon = Icons.calendar_today_outlined;

        return Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: cardBg,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Row(
                children: [
                  Icon(icon, color: AppColors.primaryTeal, size: 18),
                  const SizedBox(width: 8),
                  Text(
                    key.toUpperCase(),
                    style: TextStyle(
                      color: subColor,
                      fontSize: 9,
                      fontWeight: FontWeight.bold,
                      letterSpacing: 0.8,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                val,
                style: TextStyle(
                  color: textColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildLegalTab(
    AiAnalysisResult res,
    Color textColor,
    Color subColor,
    Color cardBg,
    Color borderColor,
  ) {
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Legal sections BNS / IPC
          Text(
            'Applicable IPC / BNS Sections',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final section in res.ipcBnsSections)
            Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: borderColor),
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.gavel,
                    color: AppColors.primaryTeal,
                    size: 20,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      section,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          // Recommendations
          Text(
            'Investigation Recommendations',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          for (final rec in res.recommendations)
            Padding(
              padding: const EdgeInsets.only(bottom: 8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.check_circle_outline,
                    color: AppColors.primaryTeal,
                    size: 16,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      rec,
                      style: TextStyle(
                        color: textColor,
                        fontSize: 13,
                        height: 1.4,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 20),

          // Risk Assessment
          Text(
            'Risk Level Profile',
            style: TextStyle(
              color: textColor,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: res.riskAssessment.toLowerCase().contains('high')
                  ? Colors.redAccent.withOpacity(0.08)
                  : AppColors.primaryTeal.withOpacity(0.08),
              borderRadius: BorderRadius.circular(8),
              border: Border.all(
                color: res.riskAssessment.toLowerCase().contains('high')
                    ? Colors.redAccent
                    : AppColors.primaryTeal,
                width: 0.5,
              ),
            ),
            child: Text(
              res.riskAssessment,
              style: TextStyle(color: textColor, fontSize: 13, height: 1.4),
            ),
          ),
          const SizedBox(height: 24),

          // Mandatory Disclaimer Box
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(6),
              border: Border.all(color: Colors.amber, width: 0.5),
            ),
            child: const Row(
              children: [
                Icon(
                  Icons.warning_amber_outlined,
                  color: Colors.amber,
                  size: 20,
                ),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'AI generated suggestions. Human verification required.',
                    style: TextStyle(
                      color: Colors.amber,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildTimelineTab(
    AiAnalysisResult res,
    Color textColor,
    Color subColor,
    Color cardBg,
    Color borderColor,
  ) {
    if (res.timeline.isEmpty) {
      return Center(
        child: Text(
          'No timeline log events available.',
          style: TextStyle(color: subColor),
        ),
      );
    }

    return ListView.builder(
      itemCount: res.timeline.length,
      itemBuilder: (context, index) {
        final event = res.timeline[index];
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Vertical timeline line and node representation
            Column(
              children: [
                CircleAvatar(radius: 6, backgroundColor: AppColors.primaryTeal),
                if (index != res.timeline.length - 1)
                  Container(width: 2, height: 50, color: borderColor),
              ],
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.date,
                    style: TextStyle(
                      color: AppColors.primaryTeal,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    padding: const EdgeInsets.all(12),
                    margin: const EdgeInsets.only(bottom: 16),
                    decoration: BoxDecoration(
                      color: cardBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: borderColor),
                    ),
                    child: Text(
                      event.event,
                      style: TextStyle(color: textColor, fontSize: 13),
                    ),
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildAssistantTab(
    CaseModel c,
    Color textColor,
    Color subColor,
    Color cardBg,
    Color borderColor,
  ) {
    final quickQueries = [
      'Summarize this case',
      'Explain this FIR',
      'Suggest investigation steps',
      'What evidence is missing?',
    ];

    return Column(
      children: [
        // Chat History viewport
        Expanded(
          child: _chatMessages.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.chat_bubble_outline_outlined,
                        color: subColor,
                        size: 48,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Terminal Assistant Session Active',
                        style: TextStyle(
                          color: textColor,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        'Ask questions regarding the case files or select a suggestion.',
                        style: TextStyle(color: subColor, fontSize: 12),
                      ),
                      const SizedBox(height: 16),

                      // Render Quick suggestion buttons
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: quickQueries.map((q) {
                          return ActionChip(
                            label: Text(
                              q,
                              style: const TextStyle(fontSize: 11),
                            ),
                            backgroundColor: cardBg,
                            side: BorderSide(color: borderColor),
                            labelStyle: const TextStyle(
                              color: AppColors.primaryTeal,
                            ),
                            onPressed: () => _sendChatMessage(q, c),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                )
              : ListView.builder(
                  controller: _scrollController,
                  itemCount: _chatMessages.length,
                  padding: const EdgeInsets.only(bottom: 16),
                  itemBuilder: (context, index) {
                    final msg = _chatMessages[index];
                    final isUser = msg['role'] == 'user';
                    return Align(
                      alignment: isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: Container(
                        constraints: const BoxConstraints(maxWidth: 600),
                        margin: const EdgeInsets.symmetric(vertical: 4),
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: isUser
                              ? AppColors.primaryTeal.withOpacity(0.15)
                              : cardBg,
                          borderRadius: BorderRadius.only(
                            topLeft: const Radius.circular(8),
                            topRight: const Radius.circular(8),
                            bottomLeft: isUser
                                ? const Radius.circular(8)
                                : Radius.zero,
                            bottomRight: isUser
                                ? Radius.zero
                                : const Radius.circular(8),
                          ),
                          border: Border.all(
                            color: isUser ? AppColors.primaryTeal : borderColor,
                            width: 0.5,
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              isUser ? 'OFFICER' : 'CRIMEGPT ASSISTANT',
                              style: TextStyle(
                                color: isUser
                                    ? AppColors.primaryTeal
                                    : Colors.greenAccent,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.8,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              msg['content']!,
                              style: TextStyle(
                                color: textColor,
                                fontSize: 13,
                                height: 1.4,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        ),

        if (_isChatLoading)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8.0),
            child: Row(
              children: [
                SizedBox(
                  width: 14,
                  height: 14,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.5,
                    color: AppColors.primaryTeal,
                  ),
                ),
                SizedBox(width: 10),
                Text(
                  'CrimeGPT is processing...',
                  style: TextStyle(color: AppColors.primaryTeal, fontSize: 11),
                ),
              ],
            ),
          ),

        // Text input bar
        const Divider(height: 1),
        const SizedBox(height: 8),
        Row(
          children: [
            Expanded(
              child: TextField(
                controller: _chatInputController,
                style: TextStyle(color: textColor),
                decoration: const InputDecoration(
                  hintText:
                      'Enter inquiry (e.g. List sections, find missing evidence)...',
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                onSubmitted: (val) => _sendChatMessage(val, c),
              ),
            ),
            const SizedBox(width: 8),
            IconButton(
              icon: const Icon(Icons.send, color: AppColors.primaryTeal),
              onPressed: () => _sendChatMessage(_chatInputController.text, c),
            ),
          ],
        ),
      ],
    );
  }
}

// Math Min helper for safety
int MathMin(int a, int b) => a < b ? a : b;
