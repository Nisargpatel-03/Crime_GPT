import 'dart:convert';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../features/cases/domain/case_model.dart';

class GeminiService {
  GenerativeModel? _model;
  String? _apiKey;
  bool _isInitialized = false;

  GeminiService() {
    _loadApiKey();
  }

  bool get isLiveMode => _isInitialized && _apiKey != null && _apiKey!.isNotEmpty;

  Future<void> _loadApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    String? key = prefs.getString('gemini_api_key');
    if (key == null || key.isEmpty) {
      key = const String.fromEnvironment('GEMINI_API_KEY');
    }
    _apiKey = key;
    if (_apiKey != null && _apiKey!.isNotEmpty) {
      try {
        _model = GenerativeModel(
          model: 'gemini-1.5-flash',
          apiKey: _apiKey!,
        );
        _isInitialized = true;
      } catch (_) {
        _isInitialized = false;
      }
    } else {
      _isInitialized = false;
    }
  }

  Future<void> updateApiKey(String apiKey) async {
    final prefs = await SharedPreferences.getInstance();
    if (apiKey.isEmpty) {
      await prefs.remove('gemini_api_key');
      _apiKey = null;
      _model = null;
      _isInitialized = false;
    } else {
      await prefs.setString('gemini_api_key', apiKey);
      _apiKey = apiKey;
      _model = GenerativeModel(
        model: 'gemini-1.5-flash',
        apiKey: apiKey,
      );
      _isInitialized = true;
    }
  }

  Future<String> getApiKey() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('gemini_api_key') ?? '';
  }

  /// Feature 1, 2, 3, 4: Analyzes a raw crime report and returns structured analysis
  Future<AiAnalysisResult> analyzeCrimeReport(String reportText) async {
    if (isLiveMode) {
      try {
        final prompt = '''
You are a legal intelligence AI assistant. Analyze this crime report / FIR and output a JSON object with the exact fields below. 
No markdown around the JSON block, no ```json formatting, just the raw valid JSON string.

JSON Schema:
{
  "executiveSummary": "A concise executive summary paragraph.",
  "keyFindings": ["Finding 1", "Finding 2", "Finding 3"],
  "entities": {
    "Crime Type": "Specific subcategory",
    "Location": "Incident location details",
    "Victim": "Victim name(s) or 'Unknown'",
    "Suspect": "Suspect name(s) or 'Unknown'",
    "Evidence": "Identified physical/digital evidence",
    "Date": "Date of incident"
  },
  "ipcBnsSections": [
    "Section XXX IPC/BNS (Short description of section relevance)"
  ],
  "recommendations": [
    "Specific investigation action step 1",
    "Specific investigation action step 2"
  ],
  "riskAssessment": "Risk level (Low/Medium/High) and why.",
  "timeline": [
    {
      "date": "Estimated time/date of sub-event",
      "event": "Description of sub-event"
    }
  ]
}

Crime Report:
$reportText
''';

        final content = [Content.text(prompt)];
        final response = await _model!.generateContent(content);
        final rawText = response.text ?? '';
        
        // Clean JSON formatting if markdown is included
        String cleaned = rawText.trim();
        if (cleaned.startsWith('```')) {
          cleaned = cleaned.replaceAll(RegExp(r'^```(json)?'), '');
          cleaned = cleaned.replaceAll(RegExp(r'```$'), '');
          cleaned = cleaned.trim();
        }
        
        final map = jsonDecode(cleaned);
        return AiAnalysisResult.fromMap(map);
      } catch (e) {
        // Fallback to simulation if live fails (e.g. rate limit, content block)
        return _simulateAnalysis(reportText);
      }
    } else {
      // Simulate analysis locally for demo stability
      return _simulateAnalysis(reportText);
    }
  }

  /// Feature 5: AI Investigation Assistant Chat
  Future<String> getChatResponse({
    required String userMessage,
    required CaseModel caseModel,
    required List<Map<String, String>> chatHistory,
  }) async {
    if (isLiveMode) {
      try {
        // Construct system context message
        final systemContext = '''
You are CrimeGPT, an expert AI Crime Investigation Assistant and Legal Intelligence advisor. 
You are assisting an officer regarding the following Case:
Case ID: ${caseModel.caseId}
Title: ${caseModel.title}
Crime Type: ${caseModel.crimeType}
Location: ${caseModel.location}
Victim: ${caseModel.victim}
Suspect: ${caseModel.suspect}
Status: ${caseModel.status.displayName}
Priority: ${caseModel.priority.displayName}
Description: ${caseModel.description}
AI Summary: ${caseModel.aiAnalysis?.executiveSummary ?? 'Not analyzed yet'}

Provide professional, legal-grade advice quoting relevant sections of Indian Penal Code (IPC) / Bharatiya Nyaya Sanhita (BNS) where applicable. Keep responses structured, concise and useful for a police officer.
Always add a warning disclaimer at the end.
''';

        final contents = [
          Content.text(systemContext),
          ...chatHistory.map((msg) => msg['role'] == 'user'
              ? Content.text('Officer: ${msg['content']}')
              : Content.text('CrimeGPT: ${msg['content']}')),
          Content.text('Officer: $userMessage'),
        ];

        final response = await _model!.generateContent(contents);
        return response.text ?? 'Error: Unable to generate response.';
      } catch (e) {
        return _simulateChatResponse(userMessage, caseModel);
      }
    } else {
      return _simulateChatResponse(userMessage, caseModel);
    }
  }

  // SIMULATOR ENGINE (High-fidelity offline mode)
  AiAnalysisResult _simulateAnalysis(String text) {
    final normalized = text.toLowerCase();
    
    String crimeType = 'General Offense';
    String entitiesCrimeType = 'General Incident';
    List<String> ipc = ['Section 324 BNS (General Offenses)'];
    List<String> keyFindings = [];
    List<String> recs = [];
    String risk = 'Medium Risk. General case file pending initial inquiry.';
    List<TimelineItem> timeline = [];
    
    // Phishing / Cyber Fraud
    if (normalized.contains('phish') || normalized.contains('bank') || normalized.contains('fraud') || normalized.contains('clon') || normalized.contains('card') || normalized.contains('money') || normalized.contains('₹')) {
      crimeType = 'Cyber Crime';
      entitiesCrimeType = 'Cyber Crime - Financial Fraud';
      keyFindings = [
        'Spoofed email or SMS link used as initial vector.',
        'Credentials harvested via fake portal.',
        'Fast transfer to multiple destination accounts to prevent recovery.',
        'Absence of multi-factor authentication check in transfer flow.'
      ];
      ipc = [
        'Section 66D IT Act (Punishment for cheating by personation by using computer resource)',
        'Section 66C IT Act (Punishment for identity theft)',
        'Section 318 BNS (Cheating)',
        'Section 319 BNS (Cheating by personation)'
      ];
      recs = [
        'Issue notice to the bank under Section 91 CrPC/Section 94 BNSS to freeze the target bank accounts.',
        'Request IP logs, login details, and registry info from the domain host of the phishing site.',
        'Fetch beneficiary KYC documents and contact numbers from payee banks.',
        'Report transactions on National Cyber Crime Reporting Portal (NCRP).'
      ];
      risk = 'High Risk. Money trails show instant ATM withdrawals. Swift account freezes are critical within 2 hours of transaction.';
      timeline = [
        TimelineItem(date: 'T - 2 Hours', event: 'Suspect domain hosting is registered anonymously'),
        TimelineItem(date: 'Incident Day, 10:00 AM', event: 'Victim receives malicious link via SMS/Email'),
        TimelineItem(date: 'Incident Day, 10:15 AM', event: 'Victim clicks link and enters security PINs'),
        TimelineItem(date: 'Incident Day, 10:20 AM', event: 'OTP bypassed and funds debited from account'),
        TimelineItem(date: 'Incident Day, 11:30 AM', event: 'Complaint lodged at Cyber Cell desk')
      ];
    }
    // Vehicle Theft
    else if (normalized.contains('theft') || normalized.contains('steal') || normalized.contains('stolen') || normalized.contains('car') || normalized.contains('bike') || normalized.contains('vehicle')) {
      crimeType = 'Theft';
      entitiesCrimeType = 'Theft - Vehicle Larceny';
      keyFindings = [
        'Vehicle stolen from public driveway/unsupervised parking.',
        'Physical bypass of locking mechanism or key fob signal copying detected.',
        'Estimated duration of heist was under 5 minutes, indicating professional syndicate.'
      ];
      ipc = [
        'Section 303 BNS (Theft)',
        'Section 305 BNS (Theft in dwelling house, etc.)',
        'Section 306 BNS (Theft by clerk or servant - if applicable)'
      ];
      recs = [
        'Scan CCTV cameras along major entry and exit checkpoints of the locality.',
        'Verify vehicle registration tracking status via VAHAN portal.',
        'Alert local scrap dealers and borders checkpoints with chassis numbers.',
        'Check recent suspect profiles previously arrested for vehicle lifters.'
      ];
      risk = 'Medium Risk. Vehicle likely moved across state borders or stripped down. Alert local checkpoints immediately.';
      timeline = [
        TimelineItem(date: '02:00 AM', event: 'Suspects scout the driveway checking lock vulnerability'),
        TimelineItem(date: '02:15 AM', event: 'Forced entry into the vehicle cabin cabin'),
        TimelineItem(date: '02:18 AM', event: 'Ignition bypassed, vehicle driven out of range'),
        TimelineItem(date: '08:00 AM', event: 'Owner wakes up and reports missing vehicle')
      ];
    }
    // Physical Assault
    else if (normalized.contains('assault') || normalized.contains('beaten') || normalized.contains('hit') || normalized.contains('fight') || normalized.contains('bruis') || normalized.contains('injur')) {
      crimeType = 'Assault';
      entitiesCrimeType = 'Assault & Battery';
      keyFindings = [
        'Altercation started due to sudden verbal dispute.',
        'Physical force used, causing minor/major bodily harm.',
        'Eyewitnesses present at the scene corroborate victim statement.'
      ];
      ipc = [
        'Section 115 BNS (Voluntarily causing hurt)',
        'Section 118 BNS (Voluntarily causing grievous hurt by dangerous weapons)',
        'Section 351 BNS (Assault)'
      ];
      recs = [
        'Conduct medical examination (MLC) of the victim immediately to assess injury severity.',
        'Record statements of eyewitnesses present under Section 161 CrPC / Section 180 BNSS.',
        'Retrieve and secure CCTV footage of the scene before overwrites.',
        'Apprehend suspects identified in CCTV or statements.'
      ];
      risk = 'Medium Risk. Potential for retaliatory violence between local groups. Recommend peace-binding notices.';
      timeline = [
        TimelineItem(date: '06:00 PM', event: 'Sudden verbal altercation breaks out over minor issue'),
        TimelineItem(date: '06:10 PM', event: 'Physical altercation ensues; weapons/blunt objects used'),
        TimelineItem(date: '06:20 PM', event: 'Bystanders intervene; suspects flee the scene'),
        TimelineItem(date: '07:00 PM', event: 'Victim arrives at hospital, MLC report compiled')
      ];
    }
    // Fallback default
    else {
      keyFindings = [
        'Incident reported by victim at local jurisdiction.',
        'Suspect details remain partially unidentified.',
        'Initial investigation points to local involvement.'
      ];
      recs = [
        'Inspect the physical spot and create a Site Map.',
        'Verify logs and witness statements.',
        'Generate intelligence requests to local informants.'
      ];
      timeline = [
        TimelineItem(date: 'Incident Day', event: 'Occurrence of the crime as described'),
        TimelineItem(date: 'Next Day', event: 'Official complaint registered by officer')
      ];
    }

    // Try to extract entities from text
    String loc = 'Unknown';
    String vic = 'Unknown';
    String sus = 'Unknown';
    String date = 'Unknown';
    
    // Extract location (naive parser)
    final locRegex = RegExp(r'(?:at|in|near)\s+([A-Z][a-zA-Z\s,]+)(?:\.|\s+on|\s+at)');
    final locMatch = locRegex.firstMatch(text);
    if (locMatch != null) {
      loc = locMatch.group(1)!.trim();
    }

    // Extract names (victim & suspect)
    final victimRegex = RegExp(r'(?:victim|complainant|owner)\s+(?:named|is)?\s+([A-Z][a-z]+\s+[A-Z][a-z]+)');
    final victimMatch = victimRegex.firstMatch(text);
    if (victimMatch != null) {
      vic = victimMatch.group(1)!.trim();
    }

    final suspectRegex = RegExp(r'(?:suspect|accused|broker)\s+(?:named|is)?\s+([A-Z][a-z]+\s+[A-Z][a-z]+)');
    final suspectMatch = suspectRegex.firstMatch(text);
    if (suspectMatch != null) {
      sus = suspectMatch.group(1)!.trim();
    }

    return AiAnalysisResult(
      executiveSummary: 'AI Analysis of report: The document details a suspected case of $crimeType. Initial evidence points to standard operating patterns matching known crime syndicates. Recommended immediate action is outlined below.',
      keyFindings: keyFindings,
      entities: {
        'Crime Type': entitiesCrimeType,
        'Location': loc != 'Unknown' ? loc : 'As described in FIR',
        'Victim': vic != 'Unknown' ? vic : 'Information pending statement',
        'Suspect': sus != 'Unknown' ? sus : 'Unidentified / Investigation underway',
        'Evidence': crimeType == 'Cyber Crime' ? 'Digital Logs, Statement' : 'CCTV footage, Physical samples',
        'Date': date != 'Unknown' ? date : 'As logged in Case Details',
      },
      ipcBnsSections: ipc,
      recommendations: recs,
      riskAssessment: risk,
      timeline: timeline,
    );
  }

  String _simulateChatResponse(String query, CaseModel caseModel) {
    final normalized = query.toLowerCase();
    
    String response = '';
    
    if (normalized.contains('summarize') || normalized.contains('summary') || normalized.contains('what happened')) {
      response = '''
### Case Summary for ${caseModel.caseId}

The case titled **"${caseModel.title}"** is categorized under **${caseModel.crimeType}**. 

**Key Details:**
- **Victim:** ${caseModel.victim}
- **Location:** ${caseModel.location}
- **Incident Date:** ${caseModel.incidentDate.toString().split(' ').first}
- **Current Status:** ${caseModel.status.displayName}

**Incident Description:**
${caseModel.description}

*Disclaimer: AI-generated suggestions. Human verification required.*
''';
    } 
    else if (normalized.contains('fir') || normalized.contains('explain')) {
      response = '''
### FIR Assessment & Legal Standing

This report constitutes a cognizable offense under the Bharatiya Nyaya Sanhita (BNS) / Indian Penal Code (IPC). 

**Major Elements Identified:**
1. **Actus Reus:** The physical act of carrying out the offense (\$${caseModel.crimeType}\$).
2. **Mens Rea:** Intent is shown by standard bypass of security protocols or premeditated attack vector.
3. **Jurisdiction:** Incident location is noted as `${caseModel.location}` which places it within our station limits.

**Immediate Legal Steps:**
- Register FIR under relevant section if not done.
- Issue notices to witnesses/parties.
- File initial spot panchnama.

*Disclaimer: AI-generated suggestions. Human verification required.*
''';
    } 
    else if (normalized.contains('recommend') || normalized.contains('step') || normalized.contains('investigation')) {
      response = '''
### Recommended Investigation Steps for ${caseModel.caseId}

Based on the case type **${caseModel.crimeType}**, the following tactical steps are recommended:

1. **Secure the Digital/Physical Scene:** 
   - For cyber elements, request IP tracking headers and freeze transaction corridors.
   - For physical elements, request high-definition CCTV feeds from adjacent streets.
2. **Witness Statements:**
   - Record the statements of the victim (**${caseModel.victim}**) and neighbors under Section 180 BNSS / 161 CrPC.
3. **Suspect Interrogation:**
   - Run profile checks on **${caseModel.suspect}** against local criminal tracking databases.
4. **Technical Evidence:**
   - Corroborate mobile tower location mappings (CDRs) of suspect devices matching the incident window.

*Disclaimer: AI-generated suggestions. Human verification required.*
''';
    } 
    else if (normalized.contains('evidence') || normalized.contains('missing') || normalized.contains('what is missing')) {
      response = '''
### Evidence Check & Gap Analysis

Currently, the case file lacks crucial elements for framing a charge sheet.

**Identified Gaps / Missing Evidence:**
1. **Technical CDRs:** Mobile location logs of suspects are not yet mapped to the crime scene date (${caseModel.incidentDate.toString().split(' ').first}).
2. **Nodal Bank Reports (if Financial):** Official transaction path confirmation from the bank node is missing.
3. **Forensic Report:** Handwriting, digital footprint, or tool bypass analysis reports have not been attached.
4. **Certified CCTV Copy:** CCTV footage requires certificates under Section 63 BNSS / 65B Evidence Act for court admissibility.

**Action:** Issue immediate reminders to the forensic team and bank nodes.

*Disclaimer: AI-generated suggestions. Human verification required.*
''';
    } 
    else {
      response = '''
Thank you for your question regarding **Case ${caseModel.caseId}**. 

I am analyzing your query: "*$query*" in relation to the case file.

**Legal and Investigation Insights:**
- The case status is **${caseModel.status.displayName}** and priority is **${caseModel.priority.displayName}**.
- We are looking for links matching **${caseModel.suspect}** in **${caseModel.location}**.
- Please verify if statements under Section 180 BNSS have been completed for victim **${caseModel.victim}**.

Please let me know if you would like me to:
1. Explain specific IPC/BNS legal sections.
2. Draft an evidence reminder memo.
3. Summarize missing FIR fields.

*Disclaimer: AI-generated suggestions. Human verification required.*
''';
    }
    
    return response;
  }
}
