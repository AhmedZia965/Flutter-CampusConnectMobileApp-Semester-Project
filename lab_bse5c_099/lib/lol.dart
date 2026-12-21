
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class CRUDScreen extends StatefulWidget {
  const CRUDScreen({super.key});

  @override
  State<CRUDScreen> createState() => _CRUDScreenState();
}

class _CRUDScreenState extends State<CRUDScreen> {

  final name = TextEditingController();
  final age = TextEditingController();

  final db = FirebaseFirestore.instance.collection('students');

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD Operations'),
      ),

      body: Column(
        children: [

          TextField(
            controller: name,
            decoration: const InputDecoration(labelText: 'Name'),
          ),

          TextField(
            controller: age,
            decoration: const InputDecoration(labelText: 'Age'),
          ),

          // CREATE
          ElevatedButton(
            onPressed: () {
              db.add({
                'name': name.text,
                'age': age.text,
              }).catchError((Object error) {
                debugPrint('Add failed: $error');
              });
            },
            child: const Text('Add'),
          ),

          // READ
          Expanded(
            child: StreamBuilder(
              stream: db.snapshots(),

              builder: (context, snapshot) {

                if (snapshot.hasError) {
                  return const Center(
                    child: Text('Something went wrong. Please try again.'),
                  );
                }

                if (!snapshot.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }

                return ListView(
                  children: snapshot.data!.docs.map((doc) {

                    return ListTile(
                      title: Text(doc.data()['name']?.toString() ?? ''),
                      subtitle: Text(doc.data()['age']?.toString() ?? ''),

                      // UPDATE
                      onTap: () {
                        db.doc(doc.id).update({
                          'name': name.text,
                          'age': age.text,
                        }).catchError((Object error) {
                          debugPrint('Update failed: $error');
                        });
                      },

                      // DELETE
                      trailing: IconButton(
                        icon: const Icon(Icons.delete),
                        onPressed: () {
                          db.doc(doc.id).delete().catchError(
                            (Object error) {
                              debugPrint('Delete failed: $error');
                            },
                          );
                        },
                      ),
                    );

                  }).toList(),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
