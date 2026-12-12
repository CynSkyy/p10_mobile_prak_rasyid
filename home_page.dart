import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _todoController = TextEditingController();
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  // function untuk membuat list tugas
  void _tambahTugas() {
    final user = _auth.currentUser;
    if (user != null && _todoController.text.trim().isNotEmpty) {
      _firestore
          .collection('users')
          .doc(user.uid)
          .collection('todos')
          .add({
        'task': _todoController.text.trim(),
        'isDone': false, // status awal belum selesai
        'createdAt': Timestamp.now(),
      });

      _todoController.clear();
    }
  }

  // function untuk mengubah status selesai / belum (checkbox)
  void _toggleStatus(DocumentSnapshot doc, bool currentStatus) {
    doc.reference.update({
      'isDone': !currentStatus,
    });
  }

  @override
  void dispose() {
    _todoController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = _auth.currentUser!;
    return Scaffold(
      backgroundColor: Colors.blueGrey,
      appBar: AppBar(
        title: const Text(
          'daftar tugas anda',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: Colors.greenAccent,
        actions: [
          IconButton(
            onPressed: () => _auth.signOut(),
            icon: const Icon(Icons.logout, color: Colors.red),
          )
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.blueAccent,
                borderRadius: BorderRadius.circular(15),
              ),
              child: const ListTile(
                leading: Icon(Icons.assignment),
                title: Text('ini tugas kerjain heii'),
                subtitle: Text('catat aktivitas nya yaa'),
              ),
            ),
            const SizedBox(height: 15),
            Card(
              color: Colors.white,
              child: Padding(
                padding: const EdgeInsets.all(10),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _todoController,
                        decoration: const InputDecoration(
                          hintText: 'Masukan Tugas yang mau bikin kita stress....',
                          border: InputBorder.none,
                          prefixIcon: Icon(Icons.edit),
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: _tambahTugas,
                      icon: const Icon(Icons.add_circle_rounded),
                    )
                  ],
                ),
              ),
            ),
            const SizedBox(height: 15),
            const Text('daftar tugas dan aktivitas kamu'),
            const SizedBox(height: 15),
            Expanded(
              child: StreamBuilder<QuerySnapshot>(
                stream: _firestore
                    .collection('users')
                    .doc(user.uid)
                    .collection('todos')
                    .orderBy('createdAt', descending: true)
                    .snapshots(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(),
                    );
                  }
                  if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                    return const Center(
                      child: Text('Belum ada bahan stress nih'),
                    );
                  }

                  final docs = snapshot.data!.docs;
                  return ListView.builder(
                    itemCount: docs.length,
                    itemBuilder: (context, index) {
                      final doc = docs[index];
                      final data = doc.data() as Map<String, dynamic>;
                      final bool isDone = data['isDone'] ?? false;

                      return Card(
                        child: ListTile(
                          leading: Checkbox(
                            value: isDone,
                            activeColor: Colors.green,
                            onChanged: (value) => _toggleStatus(doc, isDone),
                          ),
                          title: Text(
                            data['task'] ?? '',
                            style: TextStyle(
                              decoration: isDone
                                  ? TextDecoration.lineThrough
                                  : TextDecoration.none,
                              color: isDone ? Colors.grey : Colors.black,
                            ),
                          ),
                          trailing: IconButton(
                            onPressed: () => doc.reference.delete(),
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                          ),
                        ),
                      );
                    },
                  );
                },
              ),
            )
          ],
        ),
      ),
    );
  }
}