import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';

class CurrencyScreen extends StatefulWidget {
  const CurrencyScreen({super.key});

  @override
  State<CurrencyScreen> createState() => _CurrencyScreenState();
}

class _CurrencyScreenState extends State<CurrencyScreen> {
  final dateController = TextEditingController();
  final codeController = TextEditingController();
  List rates = [];
  bool loading = false;
  String? error;

  Future<void> fetchRates() async {
    String date = dateController.text.trim();
    String code = codeController.text.trim().toUpperCase();
    String url = 'https://cbu.uz/ru/arkhiv-kursov-valyut/json/';

    if (date.isNotEmpty && code.isNotEmpty) {
      url += '$code/$date/';
    } else if (date.isNotEmpty) {
      url += 'all/$date/';
    }

    setState(() {
      loading = true;
      error = null;
    });

    try {
      final res = await http.get(Uri.parse(url));
      if (res.statusCode == 200) {
        setState(() {
          rates = jsonDecode(res.body);
          loading = false;
        });
      } else {
        setState(() {
          error = 'Invalid response';
          loading = false;
        });
      }
    } catch (e) {
      setState(() {
        error = e.toString();
        loading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Currency Rates (CBU.uz)')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TextField(
              controller: dateController,
              decoration: const InputDecoration(labelText: 'Date (YYYY-MM-DD)'),
            ),
            TextField(
              controller: codeController,
              decoration: const InputDecoration(
                labelText: 'Currency Code (USD, RUB, all)',
              ),
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: fetchRates,
              child: const Text('Fetch Rates'),
            ),
            const SizedBox(height: 10),
            if (loading)
              const CircularProgressIndicator()
            else if (error != null)
              Text('Error: $error')
            else
              Expanded(
                child: ListView.builder(
                  itemCount: rates.length,
                  itemBuilder: (context, index) {
                    final r = rates[index];
                    return ListTile(
                      title: Text('${r['CcyNm_UZ']} (${r['Ccy']})'),
                      subtitle: Text('Rate: ${r['Rate']} UZS'),
                    );
                  },
                ),
              ),
          ],
        ),
      ),
    );
  }
}
