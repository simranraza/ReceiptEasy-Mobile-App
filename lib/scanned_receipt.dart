class ScannedReceipt {
  final String id;
   final DateTime createdDate;
   final DateTime receiptDate;
   
   final String name;
   final String imagePath;

  ScannedReceipt({
    required this.id,
    required this.createdDate,
    required this.receiptDate,
    
    required this.name,
    required this.imagePath,      
  });

  Map<String, dynamic> toMap() => {
    'id': id,
    'createdDate': createdDate.toIso8601String(),
    'receiptDate': receiptDate.toIso8601String(),
    
    'name': name,
    'imagePath': imagePath,
  };

  factory ScannedReceipt.fromMap(Map<String, dynamic> m) => ScannedReceipt(
    id: m['id'],
    createdDate: DateTime.parse(m['createdDate']),
    receiptDate: DateTime.parse(m['receiptDate']),
    
    name: m['name'],
    imagePath: m['imagePath'],
  );
}