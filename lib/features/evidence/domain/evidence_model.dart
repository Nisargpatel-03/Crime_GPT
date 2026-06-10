class EvidenceModel {
  final String id;
  final String caseId;
  final String fileName;
  final int fileSize; // in bytes
  final String fileType; // 'image', 'pdf', etc.
  final DateTime uploadTime;
  final String url;

  EvidenceModel({
    required this.id,
    required this.caseId,
    required this.fileName,
    required this.fileSize,
    required this.fileType,
    required this.uploadTime,
    required this.url,
  });

  String get sizeFormatted {
    if (fileSize < 1024) return '$fileSize B';
    if (fileSize < 1024 * 1024) return '${(fileSize / 1024).toStringAsFixed(1)} KB';
    return '${(fileSize / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'caseId': caseId,
      'fileName': fileName,
      'fileSize': fileSize,
      'fileType': fileType,
      'uploadTime': uploadTime.toIso8601String(),
      'url': url,
    };
  }

  factory EvidenceModel.fromMap(Map<String, dynamic> map) {
    return EvidenceModel(
      id: map['id'] ?? '',
      caseId: map['caseId'] ?? '',
      fileName: map['fileName'] ?? '',
      fileSize: map['fileSize'] ?? 0,
      fileType: map['fileType'] ?? 'image',
      uploadTime: map['uploadTime'] != null
          ? DateTime.parse(map['uploadTime'])
          : DateTime.now(),
      url: map['url'] ?? '',
    );
  }
}
