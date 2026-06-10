import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../domain/case_model.dart';

class CasesRepository {
  final FirebaseFirestore? _firestore;
  bool _useDemoMode = true;

  // In-memory cases database for Demo/Mock mode
  final List<CaseModel> _mockCases = [];

  CasesRepository({FirebaseFirestore? firestore}) : _firestore = firestore {
    _useDemoMode = _firestore == null;
    if (_useDemoMode) {
      _initializeMockData();
    }
  }

  bool get isDemoMode => _useDemoMode;

  void _initializeMockData() {
    _mockCases.addAll([
      CaseModel(
        caseId: 'CSE-2026-1284',
        title: 'Online Banking Phishing Fraud',
        description: 'The victim received a phishing email claiming to be from his bank. After clicking the link and entering credentials, ₹1,25,000 was transferred from his account. The transaction was done in 3 parts to different accounts.',
        crimeType: 'Cyber Crime',
        location: 'Ahmedabad, Gujarat',
        incidentDate: DateTime(2026, 5, 25),
        victim: 'Rahul Sharma',
        suspect: 'Unknown',
        status: CaseStatus.underInvestigation,
        priority: CasePriority.high,
        summary: 'Phishing attack resulting in unauthorized electronic transfer of ₹1,25,000 via spoofed banking portal.',
        createdAt: DateTime(2026, 5, 25, 10, 30),
        aiAnalysis: AiAnalysisResult(
          executiveSummary: 'This case involves a phishing attack where the victim was tricked into revealing his banking credentials through a fake email. The fraudsters transferred ₹1,25,000 in three separate transactions to different accounts within a short time frame.',
          keyFindings: [
            'Phishing email detected as the entry point.',
            'Multiple transactions to avoid detection.',
            'Money transferred to mule accounts.',
            'Victim realized after receiving low balance alert.',
          ],
          entities: {
            'Crime Type': 'Cyber Crime - Financial Fraud',
            'Location': 'Ahmedabad, Gujarat',
            'Victim': 'Rahul Sharma',
            'Suspect': 'Unknown',
            'Evidence': 'Phishing Email, Bank Statements, Screenshots',
            'Date': '25 May 2026',
          },
          ipcBnsSections: [
            'Section 66D IT Act (Cheating by personation using computer resource)',
            'Section 318 BNS (Cheating)',
            'Section 319 BNS (Cheating by personation)',
          ],
          recommendations: [
            'Trace IP logs of the phishing website.',
            'Freeze recipient bank accounts via cyber cell portal.',
            'Request mobile tower dumps of suspect numbers if any.',
            'Analyze email headers for domain spoofing details.',
          ],
          riskAssessment: 'High Risk. The fraudulent funds are actively being withdrawn at multiple ATM locations. Immediate coordination with nodal bank officers is required.',
          timeline: [
            TimelineItem(date: '25 May, 09:15 AM', event: 'Victim receives phishing email'),
            TimelineItem(date: '25 May, 09:30 AM', event: 'Victim enters credentials on fake portal'),
            TimelineItem(date: '25 May, 09:45 AM', event: 'Three unauthorized transactions of ₹40k, ₹45k, ₹40k occur'),
            TimelineItem(date: '25 May, 10:15 AM', event: 'Victim reports FIR at local Cyber Cell'),
          ],
        ),
      ),
      CaseModel(
        caseId: 'CSE-2026-1283',
        title: 'Vehicle Theft (SUV)',
        description: 'A black Mahindra Scorpio was stolen from the owner\'s driveway overnight. CCTV footage shows two masked individuals breaking the driver\'s side lock and starting the vehicle with an emulator device.',
        crimeType: 'Theft',
        location: 'Sector 15, Gandhinagar',
        incidentDate: DateTime(2026, 5, 24),
        victim: 'Mohit Patel',
        suspect: 'Two masked men',
        status: CaseStatus.open,
        priority: CasePriority.medium,
        summary: 'Grand theft auto using keyless entry bypass emulator.',
        createdAt: DateTime(2026, 5, 24, 8, 15),
      ),
      CaseModel(
        caseId: 'CSE-2026-1282',
        title: 'Identity Theft & Loan Fraud',
        description: 'Suspect used forged PAN and Aadhaar cards of the victim to secure a personal loan of ₹5,00,000 from an online lending platform. The fraud came to light when recovery agents called the victim.',
        crimeType: 'Fraud',
        location: 'Vastrapur, Ahmedabad',
        incidentDate: DateTime(2026, 5, 24),
        victim: 'Sanjay Shah',
        suspect: 'Rakesh Verma (Fake Broker)',
        status: CaseStatus.underInvestigation,
        priority: CasePriority.high,
        summary: 'Identity theft using forged KYC documentation to secure digital loans.',
        createdAt: DateTime(2026, 5, 24, 14, 00),
      ),
      CaseModel(
        caseId: 'CSE-2026-1281',
        title: 'Physical Assault at Cyber Cafe',
        description: 'An altercation broke out between two clients over computer usage time, leading to physical battery. The victim suffered minor bruises on the shoulder. CCTV footage of the cafe has been secured.',
        crimeType: 'Assault',
        location: 'Kalupur, Ahmedabad',
        incidentDate: DateTime(2026, 5, 23),
        victim: 'Aman Mansuri',
        suspect: 'Deepak Patel',
        status: CaseStatus.closed,
        priority: CasePriority.low,
        summary: 'Assault arising from sudden provocation. Resolved through compromise.',
        createdAt: DateTime(2026, 5, 23, 19, 30),
      ),
      CaseModel(
        caseId: 'CSE-2026-1280',
        title: 'Credit Card Cloning Fraud',
        description: 'Victim reports multiple unauthorized international transactions totaling ₹45,000 on her credit card while the card was physically with her. Skimming at a local petrol pump is suspected.',
        crimeType: 'Cyber Crime',
        location: 'SG Highway, Ahmedabad',
        incidentDate: DateTime(2026, 5, 22),
        victim: 'Priya Joshi',
        suspect: 'Petrol Pump Attendant (Suspected)',
        status: CaseStatus.open,
        priority: CasePriority.medium,
        summary: 'Credit card cloning and skimming attack.',
        createdAt: DateTime(2026, 5, 22, 11, 20),
      ),
      CaseModel(
        caseId: 'CSE-2026-1279',
        title: 'Fake Government Job Scam',
        description: 'A group operated a fake recruitment office, charging candidates ₹50,000 each promising jobs in the Railways. Over 15 victims have filed complaints. Main operators are absconding.',
        crimeType: 'Fraud',
        location: 'Gita Mandir, Ahmedabad',
        incidentDate: DateTime(2026, 5, 22),
        victim: 'Harish Kumar & 14 others',
        suspect: 'Amit Mishra & Sunil Yadav',
        status: CaseStatus.closed,
        priority: CasePriority.high,
        summary: 'Job racket cheating innocent candidates under pretense of government employment.',
        createdAt: DateTime(2026, 5, 22, 16, 45),
      ),
    ]);
  }

  // Stream case list
  Stream<List<CaseModel>> watchCases() {
    if (_useDemoMode) {
      return Stream.value(_mockCases);
    } else {
      return _firestore!
          .collection('cases')
          .orderBy('createdAt', descending: true)
          .snapshots()
          .map((snapshot) => snapshot.docs
              .map((doc) => CaseModel.fromMap(doc.data()))
              .toList());
    }
  }

  Future<List<CaseModel>> getCases() async {
    if (_useDemoMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      return List.from(_mockCases);
    } else {
      final snapshot = await _firestore!
          .collection('cases')
          .orderBy('createdAt', descending: true)
          .get();
      return snapshot.docs
          .map((doc) => CaseModel.fromMap(doc.data()))
          .toList();
    }
  }

  Future<CaseModel?> getCaseById(String caseId) async {
    if (_useDemoMode) {
      await Future.delayed(const Duration(milliseconds: 200));
      try {
        return _mockCases.firstWhere((c) => c.caseId == caseId);
      } catch (_) {
        return null;
      }
    } else {
      final doc = await _firestore!.collection('cases').doc(caseId).get();
      if (doc.exists) {
        return CaseModel.fromMap(doc.data()!);
      }
      return null;
    }
  }

  Future<CaseModel> createCase(CaseModel caseModel) async {
    // Generate custom case ID: CSE-YEAR-XXXX
    final year = DateTime.now().year;
    final randomDigits = const Uuid().v4().substring(0, 4).toUpperCase();
    final generatedCaseId = 'CSE-$year-$randomDigits';
    
    final finalCase = caseModel.copyWith(
      caseId: generatedCaseId,
      createdAt: DateTime.now(),
    );

    if (_useDemoMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockCases.insert(0, finalCase);
      return finalCase;
    } else {
      await _firestore!
          .collection('cases')
          .doc(generatedCaseId)
          .set(finalCase.toMap());
      return finalCase;
    }
  }

  Future<CaseModel> updateCase(CaseModel caseModel) async {
    if (_useDemoMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      final index = _mockCases.indexWhere((c) => c.caseId == caseModel.caseId);
      if (index != -1) {
        _mockCases[index] = caseModel;
        return caseModel;
      }
      throw Exception('Case not found');
    } else {
      await _firestore!
          .collection('cases')
          .doc(caseModel.caseId)
          .update(caseModel.toMap());
      return caseModel;
    }
  }

  Future<void> deleteCase(String caseId) async {
    if (_useDemoMode) {
      await Future.delayed(const Duration(milliseconds: 500));
      _mockCases.removeWhere((c) => c.caseId == caseId);
    } else {
      await _firestore!.collection('cases').doc(caseId).delete();
    }
  }
}
