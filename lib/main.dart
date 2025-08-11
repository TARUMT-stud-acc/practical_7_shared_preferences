import 'dart:io';

import 'package:flutter/material.dart';
import 'package:async/async.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        // This is the theme of your application.
        //
        // TRY THIS: Try running your application with "flutter run". You'll see
        // the application has a purple toolbar. Then, without quitting the app,
        // try changing the seedColor in the colorScheme below to Colors.green
        // and then invoke "hot reload" (save your changes or press the "hot
        // reload" button in a Flutter-supported IDE, or press "r" if you used
        // the command line to start the app).
        //
        // Notice that the counter didn't reset back to zero; the application
        // state is not lost during the reload. To reset the state, use hot
        // restart instead.
        //
        // This works for code too, not just values: Most code changes can be
        // tested with just a hot reload.
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const MyHomePage(title: 'Flutter Demo Home Page'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  //practical test
  final _nameEditingCtrl = TextEditingController();
  final _emailEditingCtrl = TextEditingController();

  // create file hame and image provider instances
  File? _image;
  final picker = ImagePicker();

  // Get profile image
  Future getImageFromGallery() async {
    final pickedFile = await picker.pickImage(source: ImageSource.gallery);

    if (pickedFile != null) {
      setState(() {
        _image = File(pickedFile.path); //selecting image pass to the file
      });
    }


  }

  Future<void> savePicture() async {
    if (_image != null) {
      try {
        final appDocDir = await getApplicationDocumentsDirectory();
        final newImagePath = '${appDocDir.path}/profile.png';
        await _image!.copy(newImagePath); //COPY IMAGE TO YOUR APPLICATION
        print('File image copied successfully to $newImagePath');
      } catch (e) {
        AlertDialog(
          title: const Text('Profile Image'),
          content: SingleChildScrollView(
            child: ListBody(
              children: [
                Text('Profile Image'),
                Text('Profile Image file is missing.'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: Navigator.of(context).pop,
              child: Text('Close'),
            ),
          ],
        );
      }
    }
  }

  Future<void> _loadProfileImage() async {
    final appDocDir = await getApplicationDocumentsDirectory();
    final imagePath = '${appDocDir.path}/profile.png';

    final file = File(imagePath);

    if (await file.exists()) {
      setState(() {
        _image = file;
        print('File path = $imagePath');
      });
    }
  }

  Future<void> _loadProfile() async {
    //data comes to you afterwards
    final prefs = await SharedPreferences.getInstance();
    _nameEditingCtrl.text = prefs.getString('name') ?? ""; //
    _emailEditingCtrl.text = prefs.getString('email') ?? "";
  }

  Future<void> _updateProfile() async {
    final prefs =
        await SharedPreferences.getInstance(); //use await to get first
    prefs.setString('name', _nameEditingCtrl.text);
    prefs.setString('email', _emailEditingCtrl.text);
  }

  @override
  void initState() {
    _loadProfile();
    _loadProfileImage();
    super.initState();
  }

  @override
  void dispose() {
    super.dispose();
    _nameEditingCtrl.dispose();
    _emailEditingCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        // TRY THIS: Try changing the color here to a specific color (to
        // Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
        // change color while the other colors stay the same.
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,

        title: Text(widget.title),
      ),
      body: Center(
        // Center is a layout widget. It takes a single child and positions it
        // in the middle of the parent.
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            _image == null
                ? Icon(Icons.person, size: 150)
                : Image.file(_image!, width: 150, height: 150),
            IconButton(
              onPressed: () {
                getImageFromGallery();
              },
              icon: Icon(Icons.edit),
              color: Colors.grey,
            ),
            TextField(
              controller: _nameEditingCtrl,
              keyboardType: TextInputType.name,
              decoration: const InputDecoration(labelText: 'Name'),
            ),
            const SizedBox(),
            TextField(
              controller: _emailEditingCtrl,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'Email'),
            ),
            Expanded(child: SizedBox()),
            ElevatedButton(
              onPressed: () {
                savePicture();
                _updateProfile();

                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text('Profile Updated!')));
              },

              child: Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
