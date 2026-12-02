import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const CalculadoraApp());
}

class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculadora',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0D0D0F),
      ),
      home: const CalculadoraPage(),
    );
  }
}

class _HistorialItem {
  final String expresion;
  final String resultado;

  const _HistorialItem({required this.expresion, required this.resultado});
}

class CalculadoraPage extends StatefulWidget {
  const CalculadoraPage({super.key});

  @override
  State<CalculadoraPage> createState() => _CalculadoraPageState();
}

class _CalculadoraPageState extends State<CalculadoraPage> {
  String _display = '0';
  String _expresion = '';
  double? _primerNumero;
  String? _operador;
  bool _limpiarAlEscribir = false;
  bool _modoCientifico = false;
  final List<_HistorialItem> _historial = [];

  void _onPresionar(String valor) {
    HapticFeedback.lightImpact();
    setState(() {
      switch (valor) {
        case 'C':
          _limpiarTodo();
          break;
        case '⌫':
          _borrarUltimo();
          break;
        case '+/-':
          _cambiarSigno();
          break;
        case '%':
          _aplicarPorcentaje();
          break;
        case '√':
          _aplicarRaiz();
          break;
        case 'x²':
          _aplicarCuadrado();
          break;
        case '1/x':
          _aplicarInverso();
          break;
        case 'π':
          _insertarPi();
          break;
        case '+':
        case '-':
        case '×':
        case '÷':
          _seleccionarOperador(valor);
          break;
        case '=':
          _calcularResultado();
          break;
        case '.':
          _agregarPunto();
          break;
        default:
          _agregarDigito(valor);
      }
    });
  }

  void _limpiarTodo() {
    _display = '0';
    _expresion = '';
    _primerNumero = null;
    _operador = null;
    _limpiarAlEscribir = false;
  }

  void _borrarUltimo() {
    if (_display == 'Error' || _limpiarAlEscribir) {
      _display = '0';
      _limpiarAlEscribir = false;
      return;
    }
    if (_display.length > 1) {
      _display = _display.substring(0, _display.length - 1);
      if (_display == '-') _display = '0';
    } else {
      _display = '0';
    }
  }

  void _cambiarSigno() {
    if (_display == '0' || _display == 'Error') return;
    if (_display.startsWith('-')) {
      _display = _display.substring(1);
    } else {
      _display = '-$_display';
    }
  }

  void _aplicarPorcentaje() {
    final numero = double.tryParse(_display);
    if (numero == null) return;
    _display = _formatearNumero(numero / 100);
  }

  void _aplicarRaiz() {
    final numero = double.tryParse(_display);
    if (numero == null || numero < 0) {
      _display = 'Error';
      _limpiarAlEscribir = true;
      return;
    }
    final res = _formatearNumero(math.sqrt(numero));
    _expresion = '√(${_formatearNumero(numero)}) =';
    _display = res;
    _limpiarAlEscribir = true;
    _agregarAlHistorial(_expresion, res);
  }

  void _aplicarCuadrado() {
    final numero = double.tryParse(_display);
    if (numero == null) return;
    final res = _formatearNumero(numero * numero);
    _expresion = '(${_formatearNumero(numero)})² =';
    _display = res;
    _limpiarAlEscribir = true;
    _agregarAlHistorial(_expresion, res);
  }

  void _aplicarInverso() {
    final numero = double.tryParse(_display);
    if (numero == null || numero == 0) {
      _display = 'Error';
      _limpiarAlEscribir = true;
      return;
    }
    final res = _formatearNumero(1 / numero);
    _expresion = '1/(${_formatearNumero(numero)}) =';
    _display = res;
    _limpiarAlEscribir = true;
    _agregarAlHistorial(_expresion, res);
  }

  void _insertarPi() {
    _display = _formatearNumero(math.pi);
    _limpiarAlEscribir = false;
  }

  void _agregarDigito(String digito) {
    if (_display == 'Error' || _limpiarAlEscribir) {
      _display = digito;
      _limpiarAlEscribir = false;
    } else if (_display == '0') {
      _display = digito;
    } else if (_display.length < 14) {
      _display += digito;
    }
  }

  void _agregarPunto() {
    if (_display == 'Error' || _limpiarAlEscribir) {
      _display = '0.';
      _limpiarAlEscribir = false;
      return;
    }
    if (!_display.contains('.')) {
      _display += '.';
    }
  }

  void _seleccionarOperador(String nuevoOperador) {
    if (_display == 'Error') return;

    if (_primerNumero != null && _operador != null && !_limpiarAlEscribir) {
      _calcularResultado(continuarConOperador: nuevoOperador);
      return;
    }

    _primerNumero = double.tryParse(_display);
    _operador = nuevoOperador;
    _expresion = '${_formatearNumero(_primerNumero ?? 0)} $nuevoOperador';
    _limpiarAlEscribir = true;
  }

  void _calcularResultado({String? continuarConOperador}) {
    if (_primerNumero == null || _operador == null) return;
    final segundoNumero = double.tryParse(_display);
    if (segundoNumero == null) return;

    double? resultado;
    switch (_operador) {
      case '+':
        resultado = _primerNumero! + segundoNumero;
        break;
      case '-':
        resultado = _primerNumero! - segundoNumero;
        break;
      case '×':
        resultado = _primerNumero! * segundoNumero;
        break;
      case '÷':
        if (segundoNumero == 0) {
          _display = 'Error';
          _expresion = '';
          _primerNumero = null;
          _operador = null;
          _limpiarAlEscribir = true;
          return;
        }
        resultado = _primerNumero! / segundoNumero;
        break;
    }

    if (resultado == null) return;

    final resultadoTexto = _formatearNumero(resultado);
    if (continuarConOperador != null) {
      _primerNumero = resultado;
      _operador = continuarConOperador;
      _expresion = '$resultadoTexto $continuarConOperador';
      _display = resultadoTexto;
      _limpiarAlEscribir = true;
    } else {
      final expr =
          '${_formatearNumero(_primerNumero!)} $_operador ${_formatearNumero(segundoNumero)} =';
      _expresion = expr;
      _display = resultadoTexto;
      _primerNumero = null;
      _operador = null;
      _limpiarAlEscribir = true;
      _agregarAlHistorial(expr, resultadoTexto);
    }
  }

  void _agregarAlHistorial(String expresion, String resultado) {
    if (resultado == 'Error') return;
    _historial.insert(
      0,
      _HistorialItem(expresion: expresion, resultado: resultado),
    );
    if (_historial.length > 50) {
      _historial.removeLast();
    }
  }

  String _formatearNumero(double numero) {
    if (numero.isNaN || numero.isInfinite) return 'Error';
    if (numero == numero.truncateToDouble() && numero.abs() < 1e15) {
      return numero.toInt().toString();
    }
    return double.parse(numero.toStringAsPrecision(10)).toString();
  }

  String _formatearConComas(String valor) {
    if (valor == 'Error' || valor.contains('e') || valor.contains('E')) {
      return valor;
    }
    final negativo = valor.startsWith('-');
    final limpio = negativo ? valor.substring(1) : valor;
    final partes = limpio.split('.');
    final entero = partes[0];

    final buffer = StringBuffer();
    for (int i = 0; i < entero.length; i++) {
      final posDesdeDerecha = entero.length - i;
      if (i > 0 && posDesdeDerecha % 3 == 0) {
        buffer.write(',');
      }
      buffer.write(entero[i]);
    }

    final decimal = partes.length > 1 ? '.${partes[1]}' : '';
    return '${negativo ? '-' : ''}${buffer.toString()}$decimal';
  }

  void _copiarResultado() {
    if (_display == 'Error') return;
    Clipboard.setData(ClipboardData(text: _display));
    HapticFeedback.mediumImpact();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Resultado copiado al portapapeles'),
        duration: Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _mostrarHistorial() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1C1C1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Historial',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                    if (_historial.isNotEmpty)
                      TextButton(
                        onPressed: () {
                          setState(() => _historial.clear());
                          Navigator.pop(context);
                        },
                        child: const Text(
                          'Borrar todo',
                          style: TextStyle(color: Color(0xFFFF9500)),
                        ),
                      ),
                  ],
                ),
                const Divider(color: Color(0xFF2C2C2E)),
                if (_historial.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      'Aún no hay operaciones',
                      style: TextStyle(color: Color(0xFF8E8E93), fontSize: 16),
                    ),
                  )
                else
                  Flexible(
                    child: ListView.separated(
                      shrinkWrap: true,
                      itemCount: _historial.length,
                      separatorBuilder: (_, __) =>
                          const Divider(color: Color(0xFF2C2C2E), height: 1),
                      itemBuilder: (context, index) {
                        final item = _historial[index];
                        return ListTile(
                          contentPadding: EdgeInsets.zero,
                          title: Text(
                            item.expresion,
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Color(0xFF8E8E93),
                              fontSize: 15,
                            ),
                          ),
                          subtitle: Text(
                            _formatearConComas(item.resultado),
                            textAlign: TextAlign.right,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 22,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          onTap: () {
                            setState(() {
                              _display = item.resultado;
                              _expresion = item.expresion;
                              _limpiarAlEscribir = true;
                            });
                            Navigator.pop(context);
                          },
                        );
                      },
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final filas = [
      ['C', '⌫', '%', '÷'],
      ['7', '8', '9', '×'],
      ['4', '5', '6', '-'],
      ['1', '2', '3', '+'],
      ['+/-', '0', '.', '='],
    ];
    final filaCientifica = ['√', 'x²', '1/x', 'π'];

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Barra superior (Historial y Modo Científico)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: const Icon(Icons.history, color: Color(0xFF9E9E9E)),
                    tooltip: 'Historial',
                    onPressed: _mostrarHistorial,
                  ),
                  TextButton.icon(
                    onPressed: () {
                      HapticFeedback.selectionClick();
                      setState(() => _modoCientifico = !_modoCientifico);
                    },
                    icon: Icon(
                      Icons.functions,
                      size: 18,
                      color: _modoCientifico
                          ? const Color(0xFFFF9500)
                          : const Color(0xFF9E9E9E),
                    ),
                    label: Text(
                      'Científica',
                      style: TextStyle(
                        color: _modoCientifico
                            ? const Color(0xFFFF9500)
                            : const Color(0xFF9E9E9E),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Pantalla de resultados (mantén presionado para copiar)
            Expanded(
              flex: 2,
              child: GestureDetector(
                onLongPress: _copiarResultado,
                behavior: HitTestBehavior.opaque,
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 12,
                  ),
                  alignment: Alignment.bottomRight,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        _expresion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 22,
                          color: Color(0xFF8E8E93),
                        ),
                      ),
                      const SizedBox(height: 8),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerRight,
                        child: Text(
                          _formatearConComas(_display),
                          style: const TextStyle(
                            fontSize: 64,
                            fontWeight: FontWeight.w300,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const Divider(color: Color(0xFF262629), height: 1),

            // Fila científica desplegable
            AnimatedSize(
              duration: const Duration(milliseconds: 200),
              curve: Curves.easeInOut,
              child: _modoCientifico
                  ? Padding(
                      padding: const EdgeInsets.fromLTRB(12, 10, 12, 0),
                      child: SizedBox(
                        height: 58,
                        child: Row(
                          children: filaCientifica.map((texto) {
                            return Expanded(
                              child: _BotonCalculadora(
                                texto: texto,
                                colorFondo: const Color(0xFF2C2C2E),
                                colorTexto: const Color(0xFFFF9500),
                                fontSize: 20,
                                onTap: () => _onPresionar(texto),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                    )
                  : const SizedBox.shrink(),
            ),

            // Teclado principal
            Expanded(
              flex: 4,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  children: filas.map((fila) {
                    return Expanded(
                      child: Row(
                        children: fila.map((texto) {
                          final activo =
                              _operador == texto && _limpiarAlEscribir;
                          return Expanded(
                            child: _BotonCalculadora(
                              texto: texto,
                              colorFondo: _colorBoton(texto, activo: activo),
                              colorTexto: _colorTexto(texto, activo: activo),
                              onTap: () => _onPresionar(texto),
                            ),
                          );
                        }).toList(),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Color _colorBoton(String texto, {bool activo = false}) {
    if (activo) return Colors.white;
    if (texto == '=' ||
        texto == '+' ||
        texto == '-' ||
        texto == '×' ||
        texto == '÷') {
      return const Color(0xFFFF9500);
    }
    if (texto == 'C' || texto == '⌫' || texto == '%') {
      return const Color(0xFF3A3A3C);
    }
    return const Color(0xFF1E1E20);
  }

  Color _colorTexto(String texto, {bool activo = false}) {
    if (activo) return const Color(0xFFFF9500);
    if (texto == 'C' || texto == '⌫' || texto == '%') {
      return const Color(0xFFFF9500);
    }
    return Colors.white;
  }
}

class _BotonCalculadora extends StatelessWidget {
  final String texto;
  final Color colorFondo;
  final Color colorTexto;
  final double fontSize;
  final VoidCallback onTap;

  const _BotonCalculadora({
    required this.texto,
    required this.colorFondo,
    required this.colorTexto,
    this.fontSize = 26,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(5),
      child: Material(
        color: colorFondo,
        borderRadius: BorderRadius.circular(22),
        elevation: 2,
        shadowColor: Colors.black54,
        child: InkWell(
          borderRadius: BorderRadius.circular(22),
          onTap: onTap,
          child: Center(
            child: Text(
              texto,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w500,
                color: colorTexto,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
