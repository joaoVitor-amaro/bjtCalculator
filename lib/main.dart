import 'package:flutter/material.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora BJT',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(primarySwatch: Colors.blue),
      home: const CalculatorScreen(),
    );
  }
}

class CalculatorScreen extends StatefulWidget {
  const CalculatorScreen({super.key});

  @override
  State<CalculatorScreen> createState() => _CalculatorScreenState();
}

class _CalculatorScreenState extends State<CalculatorScreen> {
  final vbbController = TextEditingController();
  final vccController = TextEditingController();
  final betaController = TextEditingController();
  final rbController = TextEditingController();
  final rcController = TextEditingController();

  String resultado = "";

  // =========================
  // FORMATAÇÃO AUTOMÁTICA
  // =========================
  String formatValue(double value, String unit) {
    if (value == 0) return "0 $unit";

    double absValue = value.abs();

    if (absValue < 1e-6) {
      return "${(value * 1e9).toStringAsFixed(2)} n$unit";
    } else if (absValue < 1e-3) {
      return "${(value * 1e6).toStringAsFixed(2)} µ$unit";
    } else if (absValue < 1) {
      return "${(value * 1e3).toStringAsFixed(2)} m$unit";
    } else {
      return "${value.toStringAsFixed(2)} $unit";
    }
  }

  // =========================
  // CÁLCULO
  // =========================
  void calcular() {
    try {
      double vbb = double.parse(vbbController.text);
      double vcc = double.parse(vccController.text);
      double beta = double.parse(betaController.text);
      double rb = double.parse(rbController.text);
      double rc = double.parse(rcController.text);

      double vbe = 0.7;

      double ib = (vbb - vbe) / rb;

      if (ib <= 0) {
        setState(() {
          resultado =
              "REGIÃO: CORTE\n\n"
              "IB = 0 A\n"
              "IC = 0 A\n"
              "VCE = ${formatValue(vcc, "V")}\n"
              "Potência = 0 W";
        });
        return;
      }

      double ic = beta * ib;
      double vce = vcc - (ic * rc);
      double potencia = vce * ic;

      String regiao = "ATIVA";

      if (vce <= 0.2) {
        vce = 0.2;
        potencia = vce * ic;
        regiao = "SATURAÇÃO";
      }

      setState(() {
        resultado =
            "REGIÃO: $regiao\n\n"
            "IB = ${formatValue(ib, "A")}\n"
            "IC = ${formatValue(ic, "A")}\n"
            "VCE = ${formatValue(vce, "V")}\n"
            "Potência = ${formatValue(potencia, "W")}";
      });
    } catch (e) {
      setState(() {
        resultado = "Erro nos valores";
      });
    }
  }

  // =========================
  // CAMPO INPUT
  // =========================
  Widget campo(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        keyboardType: TextInputType.number,
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }

  // =========================
  // UI
  // =========================
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Calculadora BJT")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            campo("VBB (V)", vbbController),
            campo("VCC (V)", vccController),
            campo("Beta (β)", betaController),
            campo("RB (Ω)", rbController),
            campo("RC (Ω)", rcController),
            const SizedBox(height: 20),
            ElevatedButton(
              onPressed: calcular,
              child: const Text("Calcular"),
            ),
            const SizedBox(height: 20),
            Text(
              resultado,
              style: const TextStyle(fontSize: 18),
            ),
          ],
        ),
      ),
    );
  }
}