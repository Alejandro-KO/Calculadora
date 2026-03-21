import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart'
    show rootBundle; // Necesario para cargar el logo en PDF
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

void main() {
  runApp(const Calculadora3DApp());
}

// DEFINICIÓN DE LA PALETA DE COLORES GALACTICS3D
class GalacticsColors {
  static const Color fondoProfundo = Color(
    0xFF020817,
  ); // Azul casi negro del espacio
  static const Color azulMetalico = Color(
    0xFF38BDF8,
  ); // Azul brillante del cohete/bordes
  static const Color naranjaGalactico = Color(
    0xFFF97316,
  ); // Naranja del vórtice
  static const Color grisEspacial = Color(
    0xFF1E293B,
  ); // Fondo de campos de texto
  static const Color textoPrincipal = Colors.white;
  static const Color textoSecundario = Color(0xFF94A3B8);
}

class Calculadora3DApp extends StatelessWidget {
  const Calculadora3DApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Calculadora Galactics3D',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: GalacticsColors.fondoProfundo,
        colorScheme: const ColorScheme.dark(
          primary: GalacticsColors.azulMetalico,
          secondary: GalacticsColors.naranjaGalactico,
          surface: GalacticsColors.grisEspacial,
          background: GalacticsColors.fondoProfundo,
        ),
        // Estilo global para los textos
        textTheme: const TextTheme(
          bodyLarge: TextStyle(color: GalacticsColors.textoPrincipal),
          bodyMedium: TextStyle(color: GalacticsColors.textoSecundario),
          titleMedium: TextStyle(
            color: GalacticsColors.azulMetalico,
            fontWeight: FontWeight.bold,
          ),
        ),
        // Estilo para la barra superior
        appBarTheme: const AppBarTheme(
          backgroundColor: GalacticsColors.fondoProfundo,
          foregroundColor: GalacticsColors.azulMetalico,
          centerTitle: true,
        ),
      ),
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
  // Controladores
  final gramosCtrl = TextEditingController();
  final precioKgCtrl = TextEditingController();
  final horasImpCtrl = TextEditingController();
  final minImpCtrl = TextEditingController();
  final horasManoCtrl = TextEditingController();
  final minManoCtrl = TextEditingController();
  final tarifaManoCtrl = TextEditingController();

  // Valores de configuración (con valores iniciales)
  double costoKwh = 2.5;
  double tarifaMaquina = 12.0;
  double margenGanancia = 1.30; // 30%

  final Map<String, double> consumoImpresoras = {
    "A1": 0.1,
    "P1S": 0.2,
    "Ender 3": 0.12,
  };
  String impresoraSeleccionada = "A1";

  @override
  void initState() {
    super.initState();
    _cargarConfiguracion();
  }

  Future<void> _cargarConfiguracion() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      costoKwh = prefs.getDouble('costoKwh') ?? 2.5;
      tarifaMaquina = prefs.getDouble('tarifaMaquina') ?? 12.0;
      margenGanancia = prefs.getDouble('margen') ?? 1.30;
    });
  }

  Future<void> _guardarConfiguracion(
    double kwh,
    double maq,
    double marg,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setDouble('costoKwh', kwh);
    await prefs.setDouble('tarifaMaquina', maq);
    await prefs.setDouble('margen', marg);
    _cargarConfiguracion();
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
    double costoLuz =
        tiempoImpTotal *
        (consumoImpresoras[impresoraSeleccionada] ?? 0.1) *
        costoKwh;

    double subtotal = costoMaterial + costoMaquina + costoMano + costoLuz;
    double costoConFallas = subtotal * 1.10; // 10% de margen de error

    // REDONDEO A ENTERO
    int precioFinal = (costoConFallas * margenGanancia).round();

    if (precioFinal < 50) precioFinal = 50; // Cobro mínimo

    _mostrarResultado(
      precioFinal,
      costoMaterial,
      costoLuz,
      costoMaquina,
      costoMano,
    );
  }

  // --- WHATSAPP ---
  Future<void> enviarWhatsApp(int total) async {
    final String mensaje =
        "🚀 *Cotización de Galactics3D* 🚀\n\n"
        "El presupuesto estimado para tu pieza de impresión 3D es:\n\n"
        "*TOTAL: \$$total MXN*\n\n"
        "¿Deseas confirmar tu pedido?";

    final Uri whatsappUrl = Uri.parse(
      "https://wa.me/?text=${Uri.encodeComponent(mensaje)}",
    );

    if (await canLaunchUrl(whatsappUrl)) {
      await launchUrl(whatsappUrl, mode: LaunchMode.externalApplication);
    }
  }

  // --- PDF CON LOGO ---
  Future<void> generarPDF(
    int total,
    double mat,
    double maq,
    double mano,
    double luz,
  ) async {
    final pdf = pw.Document();

    // Cargar el logo desde los assets
    final ByteData bytes = await rootBundle.load('assets/icon/logo.png');
    final Uint8List logoBytes = bytes.buffer.asUint8List();
    final pw.MemoryImage logoImage = pw.MemoryImage(logoBytes);

    // Definir colores PDF basados en tu logo (usando CMYK para impresión)
    final pdfAzul = PdfColor.fromHex('#020817');
    final pdfNaranja = PdfColor.fromHex('#F97316');

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (pw.Context context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              // Encabezado con Logo
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Container(
                    height: 60,
                    width: 60,
                    child: pw.Image(logoImage),
                  ),
                  pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.end,
                    children: [
                      pw.Text(
                        "GALACTICS 3D",
                        style: pw.TextStyle(
                          fontSize: 24,
                          fontWeight: pw.FontWeight.bold,
                          color: pdfAzul,
                        ),
                      ),
                      pw.Text(
                        "Una galaxia de posibilidades",
                        style: pw.TextStyle(
                          fontSize: 10,
                          fontStyle: pw.FontStyle.italic,
                          color: PdfColors.grey700,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              pw.Divider(thickness: 2, color: pdfNaranja),
              pw.SizedBox(height: 20),

              pw.Text(
                "Fecha: ${DateTime.now().day}/${DateTime.now().month}/${DateTime.now().year}",
              ),
              pw.SizedBox(height: 20),

              // Tabla de costos
              pw.Table(
                border: pw.TableBorder.all(color: PdfColors.grey300),
                children: [
                  _buildPdfRow(
                    "Concepto",
                    "Costo (MXN)",
                    isHeader: true,
                    colorBase: pdfAzul,
                  ),
                  _buildPdfRow(
                    "Material (Filamento)",
                    "\$${mat.toStringAsFixed(2)}",
                  ),
                  _buildPdfRow(
                    "Uso de Maquinaria",
                    "\$${maq.toStringAsFixed(2)}",
                  ),
                  _buildPdfRow(
                    "Mano de Obra / Post-proceso",
                    "\$${mano.toStringAsFixed(2)}",
                  ),
                  _buildPdfRow(
                    "Consumo Eléctrico",
                    "\$${luz.toStringAsFixed(2)}",
                  ),
                ],
              ),

              pw.SizedBox(height: 30),

              // Total Resaltado en Naranja
              pw.Align(
                alignment: pw.Alignment.centerRight,
                child: pw.Container(
                  padding: const pw.EdgeInsets.all(10),
                  decoration: pw.BoxDecoration(
                    color: pdfNaranja.flatten(),
                  ), // flatten para color sólido
                  child: pw.Text(
                    "TOTAL: \$$total MXN",
                    style: pw.TextStyle(
                      fontSize: 22,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.white,
                    ),
                  ),
                ),
              ),

              pw.Spacer(),
              pw.Center(
                child: pw.Text(
                  "¡Gracias por confiar en Galactics3D!",
                  style: pw.TextStyle(
                    fontStyle: pw.FontStyle.italic,
                    color: PdfColors.grey600,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }

  pw.TableRow _buildPdfRow(
    String label,
    String value, {
    bool isHeader = false,
    PdfColor? colorBase,
  }) {
    return pw.TableRow(
      children: [
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            label,
            style: pw.TextStyle(
              fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
              color: isHeader ? PdfColors.white : PdfColors.black,
            ),
          ),
        ),
        pw.Padding(
          padding: const pw.EdgeInsets.all(8),
          child: pw.Text(
            value,
            textAlign: pw.TextAlign.right,
            style: pw.TextStyle(
              color: isHeader ? PdfColors.white : PdfColors.black,
            ),
          ),
        ),
      ],
      decoration: isHeader
          ? pw.BoxDecoration(color: colorBase ?? PdfColors.black)
          : null,
    );
  }

  // --- DIÁLOGO DE RESULTADOS CON COLORES NUEVOS ---
  void _mostrarResultado(
    int total,
    double mat,
    double luz,
    double maq,
    double mano,
  ) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: GalacticsColors.fondoProfundo,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(15),
          side: const BorderSide(
            color: GalacticsColors.azulMetalico,
            width: 1,
          ), // Cambia 'borderSide' por 'side'
        ),
        title: const Text("Cotización Galáctica"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            _rowDetalle("Material", mat),
            _rowDetalle("Energía", luz),
            _rowDetalle("Desgaste Máq.", maq),
            _rowDetalle("Mano Obra", mano),
            const Divider(color: GalacticsColors.azulMetalico),
            Text(
              "\$$total MXN",
              style: const TextStyle(
                fontSize: 36,
                fontWeight: FontWeight.bold,
                color: GalacticsColors.naranjaGalactico,
              ),
            ),
          ],
        ),
        actions: [
          // Botón de WhatsApp
          IconButton(
            onPressed: () => enviarWhatsApp(total),
            icon: const Icon(
              Icons.send,
              color: Colors.greenAccent,
            ), // Color verde WhatsApp
          ),
          // Botón de PDF
          IconButton(
            onPressed: () => generarPDF(total, mat, maq, mano, luz),
            icon: const Icon(
              Icons.picture_as_pdf,
              color: Colors.redAccent,
            ), // Color PDF
          ),
          // Cerrar
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cerrar"),
          ),
        ],
      ),
    );
  }

  Widget _rowDetalle(String label, double valor) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            "\$${valor.toStringAsFixed(2)}",
            style: const TextStyle(color: GalacticsColors.textoPrincipal),
          ),
        ],
      ),
    );
  }

  // --- CONFIGURACIÓN ---
  void _abrirConfig() {
    final kwhC = TextEditingController(text: costoKwh.toString());
    final maqC = TextEditingController(text: tarifaMaquina.toString());
    final marC = TextEditingController(
      text: ((margenGanancia - 1) * 100).toStringAsFixed(0),
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: GalacticsColors.fondoProfundo,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
        side: const BorderSide(
          color: GalacticsColors.azulMetalico,
          width: 1,
        ), // Cambia 'borderSide' por 'side'
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(ctx).viewInsets.bottom,
          left: 20,
          right: 20,
          top: 20,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              "Configuración Galáctica",
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: GalacticsColors.azulMetalico,
              ),
            ),
            campo("Costo kWh (CFE)", kwhC, Icons.bolt),
            campo("Tarifa Máquina/hora", maqC, Icons.precision_manufacturing),
            campo("Margen de Ganancia %", marC, Icons.trending_up),
            const SizedBox(height: 25),
            SizedBox(
              width: double.infinity,
              height: 50,
              child: ElevatedButton(
                onPressed: () {
                  double nKwh = double.tryParse(kwhC.text) ?? 2.5;
                  double nMaq = double.tryParse(maqC.text) ?? 12.0;
                  double nMarg = 1 + ((double.tryParse(marC.text) ?? 30) / 100);
                  _guardarConfiguracion(nKwh, nMaq, nMarg);
                  Navigator.pop(ctx);
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: GalacticsColors.azulMetalico,
                  foregroundColor: GalacticsColors.fondoProfundo,
                ),
                child: const Text(
                  "GUARDAR CAMBIOS",
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  // --- CAMPO DE TEXTO ESTILIZADO ---
  Widget campo(String label, TextEditingController ctrl, IconData icono) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: ctrl,
        keyboardType: TextInputType.number,
        style: const TextStyle(color: GalacticsColors.textoPrincipal),
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: GalacticsColors.textoSecundario),
          prefixIcon: Icon(icono, color: GalacticsColors.azulMetalico),
          filled: true,
          fillColor: GalacticsColors.grisEspacial,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(10),
            borderSide: const BorderSide(
              color: GalacticsColors.azulMetalico,
              width: 1.5,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("GALACTICS 3D", style: TextStyle(letterSpacing: 1.5)),
        actions: [
          IconButton(onPressed: _abrirConfig, icon: const Icon(Icons.settings)),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Sección Material
            const Row(
              children: [
                Icon(
                  Icons.layers,
                  size: 16,
                  color: GalacticsColors.naranjaGalactico,
                ),
                SizedBox(width: 8),
                Text(
                  "MATERIAL",
                  style: TextStyle(
                    color: GalacticsColors.naranjaGalactico,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            campo("Gramos de filamento", gramosCtrl, Icons.scale),
            campo("Precio del KG", precioKgCtrl, Icons.payments),

            const SizedBox(height: 15),

            // Sección Equipo
            const Row(
              children: [
                Icon(
                  Icons.precision_manufacturing,
                  size: 16,
                  color: GalacticsColors.naranjaGalactico,
                ),
                SizedBox(width: 8),
                Text(
                  "EQUIPO",
                  style: TextStyle(
                    color: GalacticsColors.naranjaGalactico,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            DropdownButtonFormField<String>(
              value: impresoraSeleccionada,
              dropdownColor: GalacticsColors.grisEspacial,
              style: const TextStyle(color: GalacticsColors.textoPrincipal),
              decoration: InputDecoration(
                labelText: "Selecciona Impresora",
                labelStyle: const TextStyle(
                  color: GalacticsColors.textoSecundario,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                filled: true,
                fillColor: GalacticsColors.grisEspacial,
              ),
              items: consumoImpresoras.keys
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => impresoraSeleccionada = v!),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                Expanded(child: campo("Horas Imp", horasImpCtrl, Icons.timer)),
                const SizedBox(width: 10),
                Expanded(child: campo("Minutos", minImpCtrl, Icons.more_time)),
              ],
            ),

            const SizedBox(height: 15),

            // Sección Mano de Obra
            const Row(
              children: [
                Icon(
                  Icons.handyman,
                  size: 16,
                  color: GalacticsColors.naranjaGalactico,
                ),
                SizedBox(width: 8),
                Text(
                  "MANO DE OBRA",
                  style: TextStyle(
                    color: GalacticsColors.naranjaGalactico,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Row(
              children: [
                Expanded(child: campo("Horas", horasManoCtrl, Icons.person)),
                const SizedBox(width: 10),
                Expanded(child: campo("Minutos", minManoCtrl, Icons.more_time)),
              ],
            ),
            campo("Tarifa Mano de Obra/h", tarifaManoCtrl, Icons.work_history),

            const SizedBox(height: 35),

            // BOTÓN PRINCIPAL NARANJA VÓRTICE
            SizedBox(
              width: double.infinity,
              height: 55,
              child: ElevatedButton.icon(
                onPressed: calcularPrecio,
                icon: const Icon(Icons.blur_circular), // Icono tipo vórtice
                label: const Text(
                  "GENERAR COTIZACIÓN GALÁCTICA",
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: GalacticsColors.naranjaGalactico,
                  foregroundColor: Colors.white,
                  elevation: 5,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}
