import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';

class Homepage extends StatefulWidget {
  const Homepage({super.key});

  @override
  State<Homepage> createState() => _HomepageState();
}

class _HomepageState extends State<Homepage> {
  final CollectionReference employee = FirebaseFirestore.instance.collection(
    'employee',
  );
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  String? editID;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    super.dispose();
  }

  void openEmployeeDialog({DocumentSnapshot? doc}) {
    if (doc != null) {
      editID = doc.id;
      nameController.text = doc['name'];
      emailController.text = doc['email'];
    } else {
      editID = null;
      nameController.clear();
      emailController.clear();
    }

    showDialog(
      context: context,
      builder: (context1) =>
          AlertDialog(
            title: Text(editID == null ? 'Add Employee' : 'Edit Employee'),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameController,
                  decoration: InputDecoration(labelText: "Name"),
                ),
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(labelText: "Email"),
                ),
              ],
            ),

            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                child: Text("Cancel"),
              ),
              ElevatedButton(onPressed: () async {
                final name = nameController.text.trim();
                final email = emailController.text.trim();

                if (name.isEmpty || email.isEmpty) return;

                try {
                  if (editID == null) {
                    await employee.add({
                      'name': name,
                      'email': email,
                      'updateAt': FieldValue.serverTimestamp(),
                    });
                    Navigator.pop(context1);
                  }
                  else {
                    await employee.doc(editID).update({
                      'name': name,
                      'email': email,
                      'updateAt': FieldValue.serverTimestamp(),
                    });
                    Navigator.pop(context1);
                  }
                }
                catch (e){
                  debugPrint("FireStore Error $e");
                }
              }, child: Text(editID == null ? 'Add' : 'Update'),)
            ],
          ),
    );
  }

  Future<void> deleteEmployee (String id) async {
    try{
      await employee.doc(id).delete();
    } catch(e){
      debugPrint('Delete Error $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Employee Data"),
        centerTitle: true,
        backgroundColor: Colors.grey,
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: employee.orderBy('updateAt', descending: true).snapshots(),
        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return Center(child: Text("Something went wrong"));
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          final docs = snapshot.data!.docs;

          if (docs.isEmpty) {
            return Center(child: Text("No employee found"));
          }

          return ListView.builder(
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final doc = docs[index];
              final data = doc.data() as Map<String, dynamic>;

              return ListTile(
                title: Text(data['name']),
                subtitle: Text(data['email']),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      onPressed: () => openEmployeeDialog(doc: doc),
                      icon: Icon(Icons.edit),
                    ),
                    IconButton(
                      onPressed: () => deleteEmployee(doc.id),
                      icon: Icon(Icons.delete),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => openEmployeeDialog(),
        child: Icon(Icons.add, color: Colors.white),
        backgroundColor: Colors.blue,
      ),
    );
  }
}
