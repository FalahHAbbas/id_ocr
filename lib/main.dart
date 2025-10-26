import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:google_mlkit_text_recognition/google_mlkit_text_recognition.dart';
import 'package:cunning_document_scanner/cunning_document_scanner.dart';
import 'package:id_ocr/text_parser.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ID OCR',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const MyHomePage(),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String? _idNumber;
  String? _familyId;
  Uint8List? _frontImage;
  Uint8List? _backImage;
  final TextRecognizer _textRecognizer = TextRecognizer();

  Future<void> _scanId(bool isFront) async {
    List<String>? pictures = await CunningDocumentScanner.getPictures();

    if (pictures != null && pictures.isNotEmpty) {
      final imagePath = pictures.first;
      final imageBytes = await File(imagePath).readAsBytes();

      final inputImage = InputImage.fromFilePath(imagePath);
      final recognizedText = await _textRecognizer.processImage(inputImage);

      final parsedIdNumber = TextParser.parseIdNumber(recognizedText.text);
      final parsedFamilyId = TextParser.parseFamilyId(recognizedText.text);
      setState(() {
        if (isFront) {
          _idNumber = parsedIdNumber;
          _frontImage = imageBytes;
        } else {
          _familyId = parsedFamilyId;
          _backImage = imageBytes;
        }
      });
    }
  }

  @override
  void dispose() {
    _textRecognizer.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('ID OCR'),
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              ElevatedButton(
                onPressed: () => _scanId(true),
                child: const Text('Scan Front ID'),
              ),
              const SizedBox(height: 20),
              if (_frontImage != null)
                Image.memory(
                  _frontImage!,
                  height: 200,
                ),
              const SizedBox(height: 20),
              ElevatedButton(
                onPressed: () => _scanId(false),
                child: const Text('Scan Back ID'),
              ),
              const SizedBox(height: 20),
              if (_backImage != null)
                Image.memory(
                  _backImage!,
                  height: 200,
                ),
              const SizedBox(height: 40),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'ID Card Data:',
                        style: Theme.of(context).textTheme.headlineMedium,
                      ),
                      const SizedBox(height: 10),
                      Text('ID Number: ${_idNumber ?? 'N/A'}'),
                      Text('Family ID: ${_familyId ?? 'N/A'}'),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}