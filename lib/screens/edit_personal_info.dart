import 'package:flutter/material.dart';

class EditPersonalInfoPage extends StatefulWidget {
  @override
  _EditPersonalInfoPageState createState() => _EditPersonalInfoPageState();
}

class _EditPersonalInfoPageState extends State<EditPersonalInfoPage> {
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _oldPasswordController = TextEditingController();
  final _newPasswordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();

  void _updatePassword() {
    // Validate password change logic here
    if (_newPasswordController.text == _confirmPasswordController.text) {
      print('Password updated successfully!');
      Navigator.pop(context);
    } else {
      print('Passwords do not match!');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Edit Personal Information'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            TextFormField(
              controller: _nameController,
              decoration: InputDecoration(labelText: 'Name'),
            ),
            TextFormField(
              controller: _emailController,
              decoration: InputDecoration(labelText: 'Email'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: Text('Change Password'),
                    content: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        TextField(
                          controller: _oldPasswordController,
                          decoration: InputDecoration(labelText: 'Old Password'),
                          obscureText: true,
                        ),
                        TextField(
                          controller: _newPasswordController,
                          decoration: InputDecoration(labelText: 'New Password'),
                          obscureText: true,
                        ),
                        TextField(
                          controller: _confirmPasswordController,
                          decoration: InputDecoration(labelText: 'Confirm New Password'),
                          obscureText: true,
                        ),
                      ],
                    ),
                    actions: [
                      TextButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },
                        child: Text('Cancel'),
                      ),
                      TextButton(
                        onPressed: _updatePassword,
                        child: Text('Update'),
                      ),
                    ],
                  ),
                );
              },
              child: Text('Change Password'),
            ),
            SizedBox(height: 20),
            ElevatedButton(
              onPressed: () {
                // Save changes to name and email
                print('Name: ${_nameController.text}');
                print('Email: ${_emailController.text}');
              },
              child: Text('Save Changes'),
            ),
          ],
        ),
      ),
    );
  }
}
