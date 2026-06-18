import 'dart:math';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const MyApp());
}

class Producto {
  final String nombre;
  final double precio;

  const Producto(this.nombre, this.precio);
}

const productos = [
  Producto('Audífonos Bluetooth', 25),
  Producto('Teclado Mecánico', 45),
  Producto('Mouse Gamer', 30),
];

String simularPago() {
  final aprobado = Random().nextBool();
  return aprobado ? 'APROBADO' : 'RECHAZADO';
}

Future<void> guardarPagoFirebase({
  required String producto,
  required double total,
  required String titular,
  required String tarjeta,
  required String estado,
}) async {
  final db = FirebaseFirestore.instance;

  await db.collection('pagos_simulados').add({
    'producto': producto,
    'total': total,
    'titular': titular,
    'ultimos4': tarjeta.substring(tarjeta.length - 4),
    'estado': estado,
    'fecha': FieldValue.serverTimestamp(),
  });
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pasarela de Pago Simulada',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
        ),
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFF1E0F3E),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF4A148C),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF7C4DFF),
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: const Color(0xFF4A148C),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: BorderSide.none,
          ),
          labelStyle: const TextStyle(color: Colors.white70),
        ),
      ),
      home: const PagoPage(),
    );
  }
}

class PagoPage extends StatefulWidget {
  const PagoPage({super.key});

  @override
  State<PagoPage> createState() => _PagoPageState();
}

class _PagoPageState extends State<PagoPage> {
  final _formKey = GlobalKey<FormState>();
  final _titularCtrl = TextEditingController();
  final _tarjetaCtrl = TextEditingController();
  final _expiracionCtrl = TextEditingController();
  final _cvvCtrl = TextEditingController();
  Producto _productoSeleccionado = productos.first;
  bool _guardando = false;

  @override
  void dispose() {
    _titularCtrl.dispose();
    _tarjetaCtrl.dispose();
    _expiracionCtrl.dispose();
    _cvvCtrl.dispose();
    super.dispose();
  }

  double get _total => _productoSeleccionado.precio;

  Future<void> _realizarPago() async {
    if (!_formKey.currentState!.validate()) return;

    final estado = simularPago();

    setState(() {
      _guardando = true;
    });

    try {
      await guardarPagoFirebase(
        producto: _productoSeleccionado.nombre,
        total: _total,
        titular: _titularCtrl.text.trim(),
        tarjeta: _tarjetaCtrl.text.trim(),
        estado: estado,
      );

      if (!mounted) return;

      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => ResultadoPage(
            producto: _productoSeleccionado.nombre,
            total: _total,
            estado: estado,
            ultimos4: _tarjetaCtrl.text.trim().substring(
              _tarjetaCtrl.text.trim().length - 4,
            ),
          ),
        ),
      );
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error guardando el pago: $error')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _guardando = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Simulador de Pasarela de Pago'),
        centerTitle: true,
        actions: const [
          Padding(
            padding: EdgeInsets.only(right: 16),
            child: Icon(Icons.credit_card, size: 28),
          ),
        ],
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Color(0xFF2E075E), Color(0xFF4A148C)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(
                'Compra rápida',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 26,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              const Text(
                'Elige tu producto, completa los datos y simula una transacción segura.',
                style: TextStyle(color: Colors.white70, fontSize: 14),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color.fromRGBO(94, 53, 177, 0.18),
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: Colors.white12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Selecciona un producto',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    ...productos.map((producto) {
                      final selected = producto == _productoSeleccionado;
                      return GestureDetector(
                        onTap: () {
                          setState(() {
                            _productoSeleccionado = producto;
                          });
                        },
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
                          decoration: BoxDecoration(
                            color: selected ? const Color(0xFF7C4DFF) : const Color(0xFF311B92),
                            borderRadius: BorderRadius.circular(18),
                            boxShadow: const [
                              BoxShadow(
                                color: Color.fromRGBO(0, 0, 0, 0.2),
                                blurRadius: 10,
                                offset: Offset(0, 6),
                              ),
                            ],
                          ),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    producto.nombre,
                                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600, fontSize: 16),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    '\$${producto.precio.toStringAsFixed(2)}',
                                    style: const TextStyle(color: Colors.white70),
                                  ),
                                ],
                              ),
                              Container(
                                width: 28,
                                height: 28,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: Border.all(color: Colors.white70, width: 2),
                                  color: selected ? Colors.white : Colors.transparent,
                                ),
                                child: selected
                                    ? const Icon(Icons.check, size: 18, color: Color(0xFF4A148C))
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      );
                    }),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF4A148C),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Total a pagar',
                      style: TextStyle(color: Colors.white70, fontSize: 16),
                    ),
                    Text(
                      '\$${_total.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: _titularCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Nombre del titular',
                      ),
                      style: const TextStyle(color: Colors.white),
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Campo obligatorio';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _tarjetaCtrl,
                      decoration: const InputDecoration(
                        labelText: 'Número de tarjeta',
                      ),
                      style: const TextStyle(color: Colors.white),
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return 'Campo obligatorio';
                        }
                        if (value.trim().length < 16) {
                          return 'Debe tener al menos 16 dígitos';
                        }
                        return null;
                      },
                    ),
                    const SizedBox(height: 16),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _expiracionCtrl,
                            decoration: const InputDecoration(
                              labelText: 'Expiración',
                              hintText: 'MM/AA',
                            ),
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.datetime,
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Campo obligatorio';
                              }
                              return null;
                            },
                          ),
                        ),
                        const SizedBox(width: 16),
                        Expanded(
                          child: TextFormField(
                            controller: _cvvCtrl,
                            decoration: const InputDecoration(
                              labelText: 'CVV',
                            ),
                            style: const TextStyle(color: Colors.white),
                            keyboardType: TextInputType.number,
                            inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Campo obligatorio';
                              }
                              if (value.trim().length != 3) {
                                return 'Debe tener 3 dígitos';
                              }
                              return null;
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 24),
                    ElevatedButton(
                      onPressed: _guardando ? null : _realizarPago,
                      child: _guardando
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Text('Pagar ahora'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ResultadoPage extends StatelessWidget {
  final String producto;
  final double total;
  final String estado;
  final String ultimos4;

  const ResultadoPage({
    super.key,
    required this.producto,
    required this.total,
    required this.estado,
    required this.ultimos4,
  });

  @override
  Widget build(BuildContext context) {
    final aprobado = estado == 'APROBADO';

    return Scaffold(
      appBar: AppBar(
        title: const Text('Resultado del pago'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Icon(
              aprobado ? Icons.check_circle_outline : Icons.error_outline,
              color: aprobado ? Colors.green : Colors.red,
              size: 96,
            ),
            const SizedBox(height: 20),
            Text(
              estado,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: aprobado ? Colors.green : Colors.red,
              ),
            ),
            const SizedBox(height: 20),
            Text('Producto: $producto', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Total: \$${total.toStringAsFixed(2)}', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 8),
            Text('Tarjeta: **** **** **** $ultimos4', style: const TextStyle(fontSize: 16)),
            const SizedBox(height: 24),
            const Text(
              'La transacción se guardó en Firestore en la colección pagos_simulados.',
            ),
            const Spacer(),
            ElevatedButton(
              onPressed: () {
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              child: const Text('Volver al inicio'),
            ),
          ],
        ),
      ),
    );
  }
}
