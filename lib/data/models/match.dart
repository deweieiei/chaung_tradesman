class WorkerMatch {
  final int     id;
  final int     jobId;
  final String  jobTitle;
  final String  status; // matched / in_progress / completed / cancelled
  final double  agreedPrice;
  final String  contractorName;
  final String? contractorPhone;
  final String? scheduledAt;
  final String? startedAt;
  final String? completedAt;
  final String? cancelledAt;
  final String? cancelReason;
  final String  createdAt;
  final int?    chatRoomId;

  WorkerMatch({
    required this.id,
    required this.jobId,
    required this.jobTitle,
    required this.status,
    required this.agreedPrice,
    required this.contractorName,
    this.contractorPhone,
    this.scheduledAt,
    this.startedAt,
    this.completedAt,
    this.cancelledAt,
    this.cancelReason,
    required this.createdAt,
    this.chatRoomId,
  });

  factory WorkerMatch.fromJson(Map<String, dynamic> j) => WorkerMatch(
    id:              j['id'],
    jobId:           j['jobId'] ?? 0,
    jobTitle:        j['jobTitle'] ?? j['job']?['title'] ?? '',
    status:          j['status'] ?? 'matched',
    agreedPrice:     (j['agreedPrice'] as num?)?.toDouble() ?? 0.0,
    contractorName:  j['contractorName'] ?? j['contractor']?['firstName'] ?? '',
    contractorPhone: j['contractorPhone'] ?? j['contractor']?['phone'],
    scheduledAt:     j['scheduledAt'],
    startedAt:       j['startedAt'],
    completedAt:     j['completedAt'],
    cancelledAt:     j['cancelledAt'],
    cancelReason:    j['cancelReason'],
    createdAt:       j['createdAt'] ?? '',
    chatRoomId:      j['chatRoomId'],
  );
}
