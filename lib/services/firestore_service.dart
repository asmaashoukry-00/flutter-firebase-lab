import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class Todo {
  final String id;
  final String title;
  final bool isCompleted;
  final DateTime createdAt;
  final String userId;

  Todo({
    required this.id,
    required this.title,
    required this.isCompleted,
    required this.createdAt,
    required this.userId,
  });

  factory Todo.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return Todo(
      id: doc.id,
      title: data['title'] ?? '',
      isCompleted: data['isCompleted'] ?? false,
      createdAt: (data['createdAt'] as Timestamp).toDate(),
      userId: data['userId'] ?? '',
    );
  }

  Map<String, dynamic> toFirestore() {
    return {
      'title': title,
      'isCompleted': isCompleted,
      'createdAt': Timestamp.fromDate(createdAt),
      'userId': userId,
    };
  }
}

class FirestoreService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final User? _currentUser = FirebaseAuth.instance.currentUser;

  // Get todos stream for current user
  Stream<List<Todo>> getTodos() {
    if (_currentUser == null) return Stream.value([]);

    return _firestore
        .collection('todos')
        .where('userId', isEqualTo: _currentUser!.uid)
        .snapshots()
        .map((snapshot) =>
            snapshot.docs.map((doc) => Todo.fromFirestore(doc)).toList());
  }

  // Add new todo
  Future<void> addTodo(String title) async {
    if (_currentUser == null) return;

    await _firestore.collection('todos').add({
      'title': title,
      'isCompleted': false,
      'createdAt': Timestamp.now(),
      'userId': _currentUser!.uid,
    });
  }

  // Update todo completion status
  Future<void> updateTodoStatus(String todoId, bool isCompleted) async {
    await _firestore.collection('todos').doc(todoId).update({
      'isCompleted': isCompleted,
    });
  }

  // Delete todo
  Future<void> deleteTodo(String todoId) async {
    await _firestore.collection('todos').doc(todoId).delete();
  }
}