import 'package:cloud_firestore/cloud_firestore.dart';

class LeaveBalance {
  final int al;
  final int ml;
  final int cl;
  final int comp;

  const LeaveBalance({
    this.al = 0,
    this.ml = 0,
    this.cl = 0,
    this.comp = 0,
  });

  factory LeaveBalance.fromJson(Map<String, dynamic>? json) {
    if (json == null) return const LeaveBalance();
    return LeaveBalance(
      al: (json['al'] as num?)?.toInt() ?? 0,
      ml: (json['ml'] as num?)?.toInt() ?? 0,
      cl: (json['cl'] as num?)?.toInt() ?? 0,
      comp: (json['comp'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'al': al,
        'ml': ml,
        'cl': cl,
        'comp': comp,
      };

  int getByType(String type) {
    return switch (type) {
      'al' => al,
      'ml' => ml,
      'cl' => cl,
      'comp' => comp,
      _ => 0,
    };
  }
}

class Employee {
  final String uid;
  final String? employeeId;
  final String? name;
  final String? email;
  final String? phone;
  final String? address;
  final String? designation;
  final String? department;
  final String? position;
  final String? grade;
  final Map<String, dynamic> customFields;
  final String? officeId;
  final String? workScheduleId;
  final String? deviceUuid;
  final String? fcmToken;
  final bool isManager;
  final DateTime? joinDate;
  final LeaveBalance leaveBalances;
  final List<String> approvalLine;

  const Employee({
    required this.uid,
    this.employeeId,
    this.name,
    this.email,
    this.phone,
    this.address,
    this.designation,
    this.department,
    this.position,
    this.grade,
    this.customFields = const {},
    this.officeId,
    this.workScheduleId,
    this.deviceUuid,
    this.fcmToken,
    this.isManager = false,
    this.joinDate,
    this.leaveBalances = const LeaveBalance(),
    this.approvalLine = const [],
  });

  factory Employee.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>? ?? {};
    return Employee(
      uid: doc.id,
      employeeId: data['employeeId'] as String?,
      name: data['name'] as String?,
      email: data['email'] as String?,
      phone: data['phone'] as String?,
      address: data['address'] as String?,
      designation: data['designation'] as String?,
      department: data['department'] as String?,
      position: data['position'] as String?,
      grade: data['grade'] as String?,
      customFields:
          (data['customFields'] as Map<String, dynamic>?) ?? const {},
      officeId: data['officeId'] as String?,
      workScheduleId: data['workScheduleId'] as String?,
      deviceUuid: data['deviceUuid'] as String?,
      fcmToken: data['fcmToken'] as String?,
      isManager: data['isManager'] == true || data['isManager'] == 1,
      joinDate: (data['joinDate'] as Timestamp?)?.toDate(),
      leaveBalances: LeaveBalance.fromJson(
          data['leaveBalances'] as Map<String, dynamic>?),
      approvalLine: (data['approvalLine'] as List<dynamic>?)
              ?.map((e) => e.toString())
              .toList() ??
          const [],
    );
  }

  Map<String, dynamic> toJson() => {
        'employeeId': employeeId,
        'name': name,
        'email': email,
        'phone': phone,
        'address': address,
        'designation': designation,
        'department': department,
        'position': position,
        'grade': grade,
        'customFields': customFields,
        'officeId': officeId,
        'workScheduleId': workScheduleId,
        'deviceUuid': deviceUuid,
        'fcmToken': fcmToken,
        'isManager': isManager,
        'joinDate': joinDate != null ? Timestamp.fromDate(joinDate!) : null,
        'leaveBalances': leaveBalances.toJson(),
        'approvalLine': approvalLine,
      };

  Employee copyWith({
    String? name,
    String? email,
    String? phone,
    String? address,
    String? designation,
    String? department,
    String? position,
    String? grade,
    Map<String, dynamic>? customFields,
    String? officeId,
    String? workScheduleId,
    String? deviceUuid,
    String? fcmToken,
    bool? isManager,
    LeaveBalance? leaveBalances,
    List<String>? approvalLine,
  }) {
    return Employee(
      uid: uid,
      employeeId: employeeId,
      name: name ?? this.name,
      email: email ?? this.email,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      designation: designation ?? this.designation,
      department: department ?? this.department,
      position: position ?? this.position,
      grade: grade ?? this.grade,
      customFields: customFields ?? this.customFields,
      officeId: officeId ?? this.officeId,
      workScheduleId: workScheduleId ?? this.workScheduleId,
      deviceUuid: deviceUuid ?? this.deviceUuid,
      fcmToken: fcmToken ?? this.fcmToken,
      isManager: isManager ?? this.isManager,
      joinDate: joinDate,
      leaveBalances: leaveBalances ?? this.leaveBalances,
      approvalLine: approvalLine ?? this.approvalLine,
    );
  }
}
