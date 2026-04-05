// import 'package:flutter/material.dart';
// import '../services/firestore_service.dart';

// class EditItemPage extends StatefulWidget {
//   final String name;
//   final DateTime date;
//   final String? id; 
//   final bool isNewItem;

//   const EditItemPage({
//     super.key,
//     required this.name,
//     required this.date,
//     this.id,
//     this.isNewItem = false,
//   });

//   @override
//   State<EditItemPage> createState() => _EditItemPageState();
// }

// class _EditItemPageState extends State<EditItemPage> {
//   late TextEditingController nameController;
//   late DateTime selectedDate; // This is the variable name used in this class
//   bool isSaving = false;

//   @override
//   void initState() {
//     super.initState();
//     nameController = TextEditingController(text: widget.name);
//     selectedDate = widget.date;
//   }

//   Future<void> handleSave() async {
//     final name = nameController.text.trim();
//     if (name.isEmpty) {
//       ScaffoldMessenger.of(context).showSnackBar(
//         const SnackBar(content: Text("Please enter a name")),
//       );
//       return;
//     }

//     setState(() => isSaving = true);

//     try {
//       // 🛡️ PRO FIX: Check if ID is null OR if it is an empty string ""
//       // This prevents the "document path must be non-empty" error
//       bool shouldCreateNew = widget.isNewItem || widget.id == null || widget.id!.isEmpty;

//       if (shouldCreateNew) {
//         // ✅ Uses 'selectedDate' correctly
//         await FirestoreService.addItem(name, selectedDate);
//       } else {
//         // ✅ Uses 'selectedDate' correctly
//         await FirestoreService.updateItem(widget.id!, name, selectedDate);
//       }

//       if (mounted) Navigator.pop(context);
//     } catch (e) {
//       setState(() => isSaving = false);
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(content: Text("Error saving item: $e")),
//       );
//     }
//   }

//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       appBar: AppBar(
//         title: Text(widget.isNewItem || (widget.id?.isEmpty ?? true) 
//             ? "Confirm New Item" 
//             : "Edit Item"),
//         backgroundColor: Colors.blueAccent,
//         foregroundColor: Colors.white,
//       ),
//       body: Padding(
//         padding: const EdgeInsets.all(20),
//         child: Column(
//           crossAxisAlignment: CrossAxisAlignment.start,
//           children: [
//             const Text("Product Name", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//             const SizedBox(height: 8),
//             TextField(
//               controller: nameController,
//               decoration: InputDecoration(
//                 hintText: "e.g. Milk",
//                 border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
//                 filled: true,
//                 fillColor: Colors.grey[100],
//               ),
//             ),
//             const SizedBox(height: 25),
//             const Text("Expiration Date", style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
//             const SizedBox(height: 8),
//             InkWell(
//               onTap: () async {
//                 DateTime? picked = await showDatePicker(
//                   context: context,
//                   initialDate: selectedDate,
//                   firstDate: DateTime.now().subtract(const Duration(days: 365)),
//                   lastDate: DateTime(2100),
//                 );
//                 if (picked != null) setState(() => selectedDate = picked);
//               },
//               child: Container(
//                 padding: const EdgeInsets.all(16),
//                 decoration: BoxDecoration(
//                   border: Border.all(color: Colors.grey.shade400),
//                   borderRadius: BorderRadius.circular(12),
//                 ),
//                 child: Row(
//                   mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                   children: [
//                     Text(
//                       "${selectedDate.day}/${selectedDate.month}/${selectedDate.year}", 
//                       style: const TextStyle(fontSize: 16)
//                     ),
//                     const Icon(Icons.calendar_month, color: Colors.blueAccent),
//                   ],
//                 ),
//               ),
//             ),
//             const Spacer(),
//             SizedBox(
//               width: double.infinity,
//               height: 55,
//               child: ElevatedButton(
//                 onPressed: isSaving ? null : handleSave,
//                 style: ElevatedButton.styleFrom(
//                   backgroundColor: Colors.blueAccent,
//                   foregroundColor: Colors.white,
//                   shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
//                   elevation: 2,
//                 ),
//                 child: isSaving 
//                   ? const CircularProgressIndicator(color: Colors.white)
//                   : Text(
//                       widget.isNewItem || (widget.id?.isEmpty ?? true) 
//                           ? "Add to Pantry" 
//                           : "Save Changes",
//                       style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)
//                     ),
//               ),
//             ),
//             const SizedBox(height: 20),
//           ],
//         ),
//       ),
//     );
//   }
// }