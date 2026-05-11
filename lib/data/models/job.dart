class Job {
  final int     id;
  final String  title;
  final String  description;
  final int     jobLevel;
  final String  budgetType;
  final double? budgetAmount;
  final String  status;
  final int     applicationCount;
  final String  provinceName;
  final String? expiresAt;
  final String  createdAt;
  final List<String> skills;

  // สำหรับช่าง: ใบสมัครของตัวเอง
  final MyApplication? myApplication;

  Job({
    required this.id,
    required this.title,
    required this.description,
    required this.jobLevel,
    required this.budgetType,
    this.budgetAmount,
    required this.status,
    required this.applicationCount,
    required this.provinceName,
    this.expiresAt,
    required this.createdAt,
    required this.skills,
    this.myApplication,
  });

  factory Job.fromJson(Map<String, dynamic> j) => Job(
    id:               j['id'],
    title:            j['title'] ?? '',
    description:      j['description'] ?? '',
    jobLevel:         j['jobLevel'] ?? 1,
    budgetType:       j['budgetType'] ?? 'open',
    budgetAmount:     (j['budgetAmount'] as num?)?.toDouble(),
    status:           j['status'] ?? 'open',
    applicationCount: j['applicationCount'] ?? 0,
    provinceName:     j['province']?['nameTh'] ?? j['provinceName'] ?? '',
    expiresAt:        j['expiresAt'],
    createdAt:        j['createdAt'] ?? '',
    skills:           (j['skills'] as List?)
                          ?.map((s) => s['nameTh'] as String? ?? '')
                          .where((s) => s.isNotEmpty)
                          .toList() ?? [],
    myApplication:    j['myApplication'] != null
                          ? MyApplication.fromJson(j['myApplication'])
                          : null,
  );
}

class MyApplication {
  final int    id;
  final String status; // pending / accepted / rejected / withdrawn
  final double proposedPrice;
  final String? message;

  MyApplication({
    required this.id,
    required this.status,
    required this.proposedPrice,
    this.message,
  });

  factory MyApplication.fromJson(Map<String, dynamic> j) => MyApplication(
    id:            j['id'],
    status:        j['status'] ?? 'pending',
    proposedPrice: (j['proposedPrice'] as num?)?.toDouble() ?? 0.0,
    message:       j['message'],
  );
}
