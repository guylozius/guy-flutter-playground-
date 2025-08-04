import 'package:flutter/material.dart';
import 'package:playground/provide/ProfileProvider.dart';
import 'package:provider/provider.dart';
import 'model/profile.dart';
import 'service/profile_service.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (_) => ProfileProvider(ProfileService())..loadProfile(),
      child: MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(title: 'Profile App', home: ProfileFormPage());
  }
}

class ProfileFormPage extends StatefulWidget {
  @override
  _ProfileFormPageState createState() => _ProfileFormPageState();
}

class _ProfileFormPageState extends State<ProfileFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _ageController = TextEditingController();
  final _bioController = TextEditingController();
  final _dateController = TextEditingController();

  DateTime? _selectedDate;
  String? _selectedGender;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final profile = context.watch<ProfileProvider>().profile;
    if (profile != null && _nameController.text.isEmpty) {
      _nameController.text = profile.name;
      _ageController.text = profile.age.toString();
      _selectedGender = profile.gender;
      _selectedDate = profile.birthday;
      _dateController.text =
          "${_selectedDate!.month}/${_selectedDate!.day}/${_selectedDate!.year}";
      _bioController.text = profile.bio;
    }
  }

  void _saveProfile() {
    if (_formKey.currentState!.validate()) {
      final profile = Profile(
        name: _nameController.text,
        age: int.parse(_ageController.text),
        gender: _selectedGender ?? '',
        birthday: _selectedDate!,
        bio: _bioController.text,
      );

      context.read<ProfileProvider>().saveProfile(profile);

      Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (_) => ProfileSummaryPage(
                name: profile.name,
                age: profile.age,
                bio: profile.bio,
                gender: profile.gender,
                selectedDate: profile.birthday,
              ),
        ),
      );
    }
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
        _dateController.text = "${picked.month}/${picked.day}/${picked.year}";
      });
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _ageController.dispose();
    _bioController.dispose();
    _dateController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Edit Profile")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _nameController,
                decoration: InputDecoration(labelText: "Full Name"),
                validator:
                    (v) => v == null || v.trim().isEmpty ? "Required" : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _ageController,
                decoration: InputDecoration(labelText: "Age"),
                keyboardType: TextInputType.number,
                validator: (v) {
                  final age = int.tryParse(v ?? '');
                  if (age == null || age < 13) return "Must be 13 or older";
                  return null;
                },
              ),
              SizedBox(height: 12),
              DropdownButtonFormField<String>(
                value: _selectedGender,
                decoration: InputDecoration(labelText: "Gender"),
                items:
                    ["Male", "Female", "Other", "Prefer not to say"]
                        .map((g) => DropdownMenuItem(value: g, child: Text(g)))
                        .toList(),
                onChanged: (v) => setState(() => _selectedGender = v),
                validator:
                    (v) =>
                        v == null || v.isEmpty
                            ? "Please select a gender"
                            : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _dateController,
                readOnly: true,
                onTap: _pickDate,
                decoration: InputDecoration(
                  labelText: "Birthday",
                  suffixIcon: Icon(Icons.calendar_today),
                ),
                validator: (v) => v == null || v.isEmpty ? "Pick a date" : null,
              ),
              SizedBox(height: 12),
              TextFormField(
                controller: _bioController,
                decoration: InputDecoration(labelText: "Bio"),
                maxLines: 3,
              ),
              SizedBox(height: 24),
              ElevatedButton(
                onPressed: _saveProfile,
                child: Text("Save Profile"),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ProfileSummaryPage extends StatelessWidget {
  final String name;
  final int age;
  final String bio;
  final String gender;
  final DateTime selectedDate;

  const ProfileSummaryPage({
    required this.name,
    required this.age,
    required this.bio,
    required this.gender,
    required this.selectedDate,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile Summary")),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Name: $name", style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text("Age: $age", style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text("Gender: $gender", style: TextStyle(fontSize: 20)),
            SizedBox(height: 8),
            Text(
              "DOB: ${selectedDate.month}/ ${selectedDate.day}/ ${selectedDate.year}",
              style: TextStyle(fontSize: 20),
            ),
            SizedBox(height: 8),
            Text(
              "Bio: ${bio.isNotEmpty ? bio : "No bio provided"}",
              style: TextStyle(fontSize: 20),
            ),
          ],
        ),
      ),
    );
  }
}
