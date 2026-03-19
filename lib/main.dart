import 'package:flutter/material.dart';

void main() {
  runApp(const Calculadora3DApp());
}

class Calculadora3DApp extends StatelessWidget {
  const Calculadora3DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora Galactics3D',
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: Colors.blue),
      home: const Calculadora3D(),
    );
  }
}

class Calculadora3D extends StatefulWidget {
  const Calculadora3D({super.key});

  @override
  State<Calculadora3D> createState() => _Calculadora3DState();
}

class _Calculadora3DState extends State<Calculadora3D> {
  final gramosCtrl = TextEditingController();
  final precioKgCtrl = TextEditingController();
  final horasImpCtrl = TextEditingController();
  final minImpCtrl = TextEditingController();
  final horasManoCtrl = TextEditingController();
  final minManoCtrl = TextEditingController();
  final tarifaManoCtrl = TextEditingController();

  // CONFIGURACIÓN (valores fijos)
  static const double costoKwh = 2.0;
  static const double tarifaMaquina = 8.0;

  final Map<String, double> consumoImpresoras = {"A1": 0.1, "P1S": 0.2};

  String impresoraSeleccionada = "A1";

  @override
  void dispose() {
    gramosCtrl.dispose();
    precioKgCtrl.dispose();
    horasImpCtrl.dispose();
    minImpCtrl.dispose();
    horasManoCtrl.dispose();
    minManoCtrl.dispose();
    tarifaManoCtrl.dispose();
    super.dispose();
  }

  void calcularPrecio() {
    double gramos = double.tryParse(gramosCtrl.text) ?? 0;
    double precioKg = double.tryParse(precioKgCtrl.text) ?? 0;
    double horasImp = double.tryParse(horasImpCtrl.text) ?? 0;
    double minImp = double.tryParse(minImpCtrl.text) ?? 0;
    double horasMano = double.tryParse(horasManoCtrl.text) ?? 0;
    double minMano = double.tryParse(minManoCtrl.text) ?? 0;
    double tarifaMano = double.tryParse(tarifaManoCtrl.text) ?? 0;

    if (gramos <= 0 || precioKg <= 0) return;

    double tiempoImpTotal = horasImp + (minImp / 60);
    double tiempoManoTotal = horasMano + (minMano / 60);

    double costoMaterial = (gramos / 1000) * precioKg;
    double costoMaquina = tiempoImpTotal * tarifaMaquina;
    double costoMano = tiempoManoTotal * tarifaMano;

    double consumoHora = consumoImpresoras[impresoraSeleccionada] ?? 0.1;
    double consumoTotal = tiempoImpTotal * consumoHora;
    double costoLuz = consumoTotal * costoKwh;

    double subtotal = costoMaterial + costoMaquina + costoMano + costoLuz;

    double costoBase = subtotal * 1.10; // desgaste
    double precioFinal = costoBase * 1.30; // margen

    // mínimo de cobro
    if (precioFinal < 50) precioFinal = 50;

    _mostrarResultado(
      precioFinal,
      costoMaterial,
      costoLuz,
      costoMaquina,
      costoMano,
    );
  }

  void _mostrarResultado(
    double resultado,
    double costoMaterial,
    double costoLuz,
    double costoMaquina,
    double costoMano,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: const Text("Presupuesto Estimado"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text("Material: \$${costoMaterial.toStringAsFixed(2)}"),
            Text("Luz: \$${costoLuz.toStringAsFixed(2)}"),
            Text("Máquina: \$${costoMaquina.toStringAsFixed(2)}"),
            Text("Mano de obra: \$${costoMano.toStringAsFixed(2)}"),
            const Divider(),
            Text(
              "TOTAL: \$${resultado.toStringAsFixed(2)} MXN",
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Colors.green,
              ),
            ),
          ],
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Entendido"),
          ),
        ],
      ),
    );
  }

  Widget campo(String label, TextEditingController ctrl, IconData icono) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: TextField(
        controller: ctrl,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icono),
          border: const OutlineInputBorder(),
          filled: true,
          fillColor: Colors.grey.shade50,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Cotizador Galactics3D"),
        centerTitle: true,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            const Text(
              "Material",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            campo("Gramos", gramosCtrl, Icons.scale),
            campo("Precio por kg", precioKgCtrl, Icons.payments),

            const SizedBox(height: 10),

            DropdownButtonFormField<String>(
              initialValue: impresoraSeleccionada,
              decoration: const InputDecoration(
                labelText: "Impresora",
                border: OutlineInputBorder(),
              ),
              items: consumoImpresoras.keys.map((imp) {
                return DropdownMenuItem(value: imp, child: Text(imp));
              }).toList(),
              onChanged: (value) {
                setState(() {
                  impresoraSeleccionada = value!;
                });
              },
            ),

            const SizedBox(height: 10),

            const Text(
              "Tiempo de impresión",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Expanded(child: campo("Horas", horasImpCtrl, Icons.timer)),
                const SizedBox(width: 10),
                Expanded(child: campo("Minutos", minImpCtrl, Icons.more_time)),
              ],
            ),

            const SizedBox(height: 10),

            const Text(
              "Mano de obra",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Row(
              children: [
                Expanded(child: campo("Horas", horasManoCtrl, Icons.person)),
                const SizedBox(width: 10),
                Expanded(child: campo("Minutos", minManoCtrl, Icons.more_time)),
              ],
            ),
            campo("Tarifa por hora", tarifaManoCtrl, Icons.work),

            const SizedBox(height: 20),

            ElevatedButton.icon(
              onPressed: calcularPrecio,
              icon: const Icon(Icons.calculate),
              label: const Text("CALCULAR"),
              style: ElevatedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 15),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
