import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: TitanicScreen(),
    );
  }
}

class TitanicScreen extends StatefulWidget {
  const TitanicScreen({super.key});

  @override
  State<TitanicScreen> createState() => _TitanicScreenState();
}

class _TitanicScreenState extends State<TitanicScreen> {
  final TextEditingController ageController = TextEditingController();

  int? selectedPclass = 3;     // default: 3rd class (most common)
  String? selectedSex = 'male'; // default: male (statistically lower survival)

  String resultMessage = '';
  bool isLoading = false;

  Future<void> predictSurvival() async {
    // Basic input validation
    if (ageController.text.trim().isEmpty ||
        selectedPclass == null ||
        selectedSex == null) {
      setState(() {
        resultMessage = 'Please fill in all fields';
      });
      return;
    }

    final ageText = ageController.text.trim();
    

    if (!RegExp(r'^\d+$').hasMatch(ageText) ) {
      setState(() {
        resultMessage = 'Age must be a whole number';
      });
      return;
    }

    final age = int.tryParse(ageText);

    if (age == null || age < 0 || age > 120 ) {
      setState(() {
        resultMessage = 'Please enter realistic values';
      });
      return;
    }

    setState(() {
      isLoading = true;
      resultMessage = '';
    });

    try {
      final response = await http.post(
        Uri.parse('http://127.0.0.1:8000/predict'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'pclass': selectedPclass,
          'age': age,
          'sex': selectedSex == 'male' ? 0 : 1,           // 'male' or 'female'
          
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final prediction = data['prediction'] as int?;

        setState(() {
          if (prediction == 1) {
            resultMessage = 'Passenger Survived 🚢';
          } else if (prediction == 0) {
            resultMessage = 'Passenger Did Not Survive ❌';
          } else {
            resultMessage = 'Unexpected prediction value';
          }
        });
      } else {
        setState(() {
          resultMessage = 'Server error (${response.statusCode})';
        });
      }
    } catch (e) {
      setState(() {
        resultMessage = 'Connection failed\n$e';
      });
    } finally {
      setState(() {
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Titanic Survival Predictor'),
        centerTitle: true,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Passenger Class
              DropdownButtonFormField<int>(
                value: selectedPclass,
                decoration: const InputDecoration(
                  labelText: 'Passenger Class',
                  border: OutlineInputBorder(),
                  helperText: '1 = 1st, 2 = 2nd, 3 = 3rd',
                ),
                items: const [
                  DropdownMenuItem(value: 1, child: Text('1st Class')),
                  DropdownMenuItem(value: 2, child: Text('2nd Class')),
                  DropdownMenuItem(value: 3, child: Text('3rd Class')),
                ],
                onChanged: (value) => setState(() => selectedPclass = value),
              ),

              const SizedBox(height: 20),

              // Sex
              DropdownButtonFormField<String>(
                value: selectedSex,
                decoration: const InputDecoration(
                  labelText: 'Sex',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'male', child: Text('Male')),
                  DropdownMenuItem(value: 'female', child: Text('Female')),
                ],
                onChanged: (value) => setState(() => selectedSex = value),
              ),

              const SizedBox(height: 20),

              // Age
              TextField(
                controller: ageController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Age',
                  border: OutlineInputBorder(),
                  hintText: 'e.g. 28',
                ),
              ),

              const SizedBox(height: 32),

              // Predict Button
              SizedBox(
                height: 54,
                child: ElevatedButton.icon(
                  onPressed: isLoading ? null : predictSurvival,
                  icon: isLoading
                      ? const SizedBox.shrink()
                      : const Icon(Icons.calculate),
                  label: isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2.5,
                            color: Colors.white,
                          ),
                        )
                      : const Text('Predict Survival', style: TextStyle(fontSize: 17)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.indigo,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 32),

              // Result
              AnimatedOpacity(
                opacity: resultMessage.isNotEmpty ? 1.0 : 0.0,
                duration: const Duration(milliseconds: 400),
                child: Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: resultMessage.contains('Survived')
                        ? Colors.green.withOpacity(0.15)
                        : resultMessage.contains('Did Not Survive')
                            ? Colors.red.withOpacity(0.15)
                            : Colors.grey.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: resultMessage.contains('Survived')
                          ? Colors.green
                          : resultMessage.contains('Did Not Survive')
                              ? Colors.red
                              : Colors.grey,
                    ),
                  ),
                  child: Text(
                    resultMessage,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w600,
                      color: resultMessage.contains('Survived')
                          ? Colors.green.shade800
                          : resultMessage.contains('Did Not Survive')
                              ? Colors.red.shade800
                              : Colors.grey.shade800,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    ageController.dispose();
    super.dispose();
  }
}