import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'firebase_options.dart';

// ENTRADA

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const LogopediaApp());
}


// NIVELES

enum Nivel { inicio, medio, conversacion }

extension NivelExt on Nivel {
  String get nombre {
    switch (this) {
      case Nivel.inicio: return 'Inicio';
      case Nivel.medio: return 'Medio';
      case Nivel.conversacion: return 'Conversación';
    }
  }
  String get key {
    switch (this) {
      case Nivel.inicio: return 'inicio';
      case Nivel.medio: return 'medio';
      case Nivel.conversacion: return 'conversacion';
    }
  }
  IconData get icono {
    switch (this) {
      case Nivel.inicio: return Icons.star_outline_rounded;
      case Nivel.medio: return Icons.auto_graph_rounded;
      case Nivel.conversacion: return Icons.forum_outlined;
    }
  }
  Color get color {
    switch (this) {
      case Nivel.inicio: return const Color(0xFF4CAF82);
      case Nivel.medio: return const Color(0xFF4A7FD4);
      case Nivel.conversacion: return const Color(0xFFE07B4F);
    }
  }
}


// MODELO

class Ficha {
  String titulo;
  List<String> items;
  Nivel nivel;

  Ficha({required this.titulo, required this.items, this.nivel = Nivel.inicio});

  Map<String, dynamic> toJson() => {
    'titulo': titulo,
    'items': items,
    'nivel': nivel.key,
  };

  factory Ficha.fromJson(Map<String, dynamic> json) {
    final nivelStr = json['nivel'] as String? ?? 'inicio';
    final nivel = Nivel.values.firstWhere(
          (n) => n.key == nivelStr,
      orElse: () => Nivel.inicio,
    );
    return Ficha(
      titulo: json['titulo'] as String,
      items: List<String>.from(json['items'] as List),
      nivel: nivel,
    );
  }
}


// FICHAS LOGOPEDIA

List<Ficha> get fichasDefault => [

  // NIVEL INICIO

  Ficha(
    titulo: 'Vocales',
    nivel: Nivel.inicio,
    items: ['a', 'e', 'i', 'o', 'u'],
  ),
  Ficha(
    titulo: 'Combinaciones de vocales',
    nivel: Nivel.inicio,
    items: [
      'ae', 'ai', 'ao', 'au',
      'ea', 'ei', 'eo', 'eu',
      'ia', 'ie', 'io', 'iu',
      'oa', 'oe', 'oi', 'ou',
      'ua', 'ue', 'ui', 'uo',
    ],
  ),
  Ficha(
    titulo: 'Sílabas con M',
    nivel: Nivel.inicio,
    items: ['ma', 'me', 'mi', 'mo', 'mu'],
  ),
  Ficha(
    titulo: 'Sílabas con P',
    nivel: Nivel.inicio,
    items: ['pa', 'pe', 'pi', 'po', 'pu'],
  ),
  Ficha(
    titulo: 'Sílabas con B',
    nivel: Nivel.inicio,
    items: ['ba', 'be', 'bi', 'bo', 'bu'],
  ),
  Ficha(
    titulo: 'Sílabas con T',
    nivel: Nivel.inicio,
    items: ['ta', 'te', 'ti', 'to', 'tu'],
  ),
  Ficha(
    titulo: 'Sílabas con D',
    nivel: Nivel.inicio,
    items: ['da', 'de', 'di', 'do', 'du'],
  ),
  Ficha(
    titulo: 'Sílabas con N',
    nivel: Nivel.inicio,
    items: ['na', 'ne', 'ni', 'no', 'nu'],
  ),
  Ficha(
    titulo: 'Sílabas con L',
    nivel: Nivel.inicio,
    items: ['la', 'le', 'li', 'lo', 'lu'],
  ),
  Ficha(
    titulo: 'Sílabas con S',
    nivel: Nivel.inicio,
    items: ['sa', 'se', 'si', 'so', 'su'],
  ),

  // NIVEL MEDIO
  Ficha(
    titulo: 'Bisílabas (CVCV)',
    nivel: Nivel.medio,
    items: ['mama', 'papa', 'mapa', 'mesa', 'pino', 'puma', 'nido', 'bota', 'dedo', 'luna'],
  ),
  Ficha(
    titulo: 'Bisílabas con L',
    nivel: Nivel.medio,
    items: ['lata', 'lelo', 'lima', 'lomo', 'luna', 'pala', 'bola', 'mole', 'tela', 'fila'],
  ),
  Ficha(
    titulo: 'Bisílabas con S',
    nivel: Nivel.medio,
    items: ['saco', 'seda', 'silo', 'soma', 'sumo', 'piso', 'rosa', 'mesa', 'paso', 'uso'],
  ),
  Ficha(
    titulo: 'Trisílabas simples',
    nivel: Nivel.medio,
    items: ['paloma', 'maleta', 'tomate', 'camino', 'salida', 'botella', 'cometa', 'patata', 'semana', 'pelota'],
  ),
  Ficha(
    titulo: 'Trisílabas con R',
    nivel: Nivel.medio,
    items: ['árbol', 'loro', 'pera', 'mariposa', 'barco', 'farola', 'parque', 'corona', 'cartera', 'oreja'],
  ),
  Ficha(
    titulo: 'Palabras con sílabas trabadas (PL, BL)',
    nivel: Nivel.medio,
    items: ['plato', 'pluma', 'plaza', 'playa', 'blusa', 'bloque', 'blanco', 'planeta', 'plátano', 'tabla'],
  ),
  Ficha(
    titulo: 'Palabras con sílabas trabadas (FL, CL, GL)',
    nivel: Nivel.medio,
    items: ['flor', 'flauta', 'fleco', 'clavo', 'clima', 'claro', 'globo', 'gloria', 'glaciar', 'clown'],
  ),
  Ficha(
    titulo: 'Palabras con sílabas trabadas (TR, DR)',
    nivel: Nivel.medio,
    items: ['tren', 'traje', 'trozo', 'drama', 'dragón', 'droga', 'trapo', 'trigo', 'truco', 'piedra'],
  ),
  Ficha(
    titulo: 'Palabras con sílabas trabadas (CR, GR, BR, FR, PR)',
    nivel: Nivel.medio,
    items: ['crema', 'granja', 'brazo', 'fresa', 'precio', 'grito', 'brillo', 'fruta', 'primo', 'cromo'],
  ),

  // NIVEL CONVERSACIÓN

  Ficha(
    titulo: 'Saludos y despedidas',
    nivel: Nivel.conversacion,
    items: ['hola', 'adiós', 'buenos días', 'buenas tardes', 'buenas noches', 'hasta luego', 'hasta pronto', 'bienvenido'],
  ),
  Ficha(
    titulo: 'Peticiones básicas',
    nivel: Nivel.conversacion,
    items: ['agua', 'comida', 'ayuda', 'más', 'no quiero', 'sí quiero', 'por favor', 'gracias', 'para', 'espera'],
  ),
  Ficha(
    titulo: 'Emociones',
    nivel: Nivel.conversacion,
    items: ['contento', 'triste', 'enfadado', 'asustado', 'cansado', 'bien', 'mal', 'dolor', 'tranquilo', 'nervioso'],
  ),
  Ficha(
    titulo: 'Frases del día a día',
    nivel: Nivel.conversacion,
    items: ['tengo hambre', 'tengo sed', 'tengo frío', 'tengo calor', 'me duele', 'quiero ir', 'no entiendo', 'repite por favor'],
  ),
  Ficha(
    titulo: 'Familia',
    nivel: Nivel.conversacion,
    items: ['mamá', 'papá', 'hermano', 'hermana', 'abuelo', 'abuela', 'tío', 'tía', 'primo', 'bebé'],
  ),
];


// FIRESTORE

class FichasService {
  static final _doc =
  FirebaseFirestore.instance.collection('fichas').doc('principal');

  static Future<List<Ficha>> cargar() async {
    final snapshot = await _doc.get();
    if (!snapshot.exists) {
      await guardar(fichasDefault);
      return fichasDefault;
    }
    final data = snapshot.data()!;
    final lista = data['lista'] as List<dynamic>;
    if (lista.isEmpty) {
      await guardar(fichasDefault);
      return fichasDefault;
    }
    return lista
        .map((e) => Ficha.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  static Future<void> guardar(List<Ficha> fichas) async {
    await _doc.set({
      'lista': fichas.map((f) => f.toJson()).toList(),
      'actualizadoEn': FieldValue.serverTimestamp(),
    });
  }
}

// APP

class LogopediaApp extends StatelessWidget {
  const LogopediaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Fichas de Logopedia',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF4A7FD4),
          brightness: Brightness.light,
        ),
      ),
      home: const PantallaAuth(),
    );
  }
}

// PANTALLA AUTH — comprueba si hay sesión activa

class PantallaAuth extends StatefulWidget {
  const PantallaAuth({super.key});

  @override
  State<PantallaAuth> createState() => _PantallaAuthState();
}

class _PantallaAuthState extends State<PantallaAuth> {
  @override
  void initState() {
    super.initState();
    _comprobarSesion();
  }

  Future<void> _comprobarSesion() async {
    await FirebaseAuth.instance.authStateChanges().first;
    final user = FirebaseAuth.instance.currentUser;
    if (!mounted) return;
    if (user != null) {
      _irACarga();
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PantallaLogin()),
      );
    }
  }

  void _irACarga() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const PantallaCarga()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5F7FF),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}

// PANTALLA LOGIN

class PantallaLogin extends StatefulWidget {
  const PantallaLogin({super.key});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _recordar = true;
  bool _verPass = false;
  bool _cargando = false;
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _login() async {
    setState(() { _cargando = true; _error = null; });
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: _emailCtrl.text.trim(),
        password: _passCtrl.text.trim(),
      );
      if (!_recordar) {
        await FirebaseAuth.instance.setPersistence(Persistence.SESSION);
      }
      if (!mounted) return;
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const PantallaCarga()),
      );
    } on FirebaseAuthException catch (e) {
      setState(() {
        _error = _mensajeError(e.code);
        _cargando = false;
      });
    }
  }

  // NOTA PARA PRODUCCIÓN: sustituir este diálogo por el envío real de email:
  // await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
  // Cuando la logopeda tenga un email real, descomentar esa línea y borrar el diálogo.
  Future<void> _recuperarPass() async {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
        title: const Row(
          children: [
            Icon(Icons.lock_reset_rounded, color: Color(0xFF4A7FD4)),
            SizedBox(width: 10),
            Text('Recuperar contraseña'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Los datos de acceso son:',
              style: TextStyle(color: Color(0xFF94A3B8), fontSize: 14),
            ),
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: const Color(0xFFF5F7FF),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F4)),
              ),
              child: const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('judithlogopeda@gmail.com',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                  SizedBox(height: 8),
                  Text(' Judith123',
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
            const SizedBox(height: 12),
            const Text(
              'Recuerda cambiar la contraseña por una segura cuando tengas tu email real.',
              style: TextStyle(fontSize: 12, color: Color(0xFF94A3B8)),
            ),
          ],
        ),
        actions: [
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF4A7FD4),
              foregroundColor: Colors.white,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              elevation: 0,
            ),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  String _mensajeError(String code) {
    switch (code) {
      case 'user-not-found': return 'No existe ninguna cuenta con ese email.';
      case 'wrong-password': return 'Contraseña incorrecta.';
      case 'invalid-email': return 'El formato del email no es válido.';
      case 'too-many-requests': return 'Demasiados intentos. Espera un momento.';
      case 'invalid-credential': return 'Email o contraseña incorrectos.';
      default: return 'Error al iniciar sesión. Inténtalo de nuevo.';
    }
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    final esTablet = ancho >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: Center(
        child: SingleChildScrollView(
          padding: EdgeInsets.all(esTablet ? 0 : 28),
          child: Container(
            width: esTablet ? 460 : double.infinity,
            padding: EdgeInsets.all(esTablet ? 48 : 32),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(28),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF94A3B8).withOpacity(0.12),
                  blurRadius: 24,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Logo / título
                Center(
                  child: Container(
                    width: 72,
                    height: 72,
                    decoration: BoxDecoration(
                      color: const Color(0xFF4A7FD4).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Icon(Icons.record_voice_over_rounded,
                        color: Color(0xFF4A7FD4), size: 38),
                  ),
                ),
                const SizedBox(height: 20),
                const Center(
                  child: Text(
                    'Fichas de Logopedia',
                    style: TextStyle(
                      fontSize: 24,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF1E293B),
                    ),
                  ),
                ),
                const SizedBox(height: 6),
                const Center(
                  child: Text(
                    'Inicia sesión para continuar',
                    style: TextStyle(fontSize: 15, color: Color(0xFF94A3B8)),
                  ),
                ),
                const SizedBox(height: 36),

                // Error
                if (_error != null) ...[
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    decoration: BoxDecoration(
                      color: Colors.red[50],
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline, color: Colors.red, size: 20),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(_error!,
                              style: const TextStyle(color: Colors.red, fontSize: 14)),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // Email
                const Text('Email',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 8),
                TextField(
                  controller: _emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  autocorrect: false,
                  decoration: InputDecoration(
                    hintText: 'tucorreo@gmail.com',
                    prefixIcon: const Icon(Icons.email_outlined,
                        color: Color(0xFF94A3B8)),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                ),
                const SizedBox(height: 20),

                // Contraseña
                const Text('Contraseña',
                    style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
                const SizedBox(height: 8),
                TextField(
                  controller: _passCtrl,
                  obscureText: !_verPass,
                  decoration: InputDecoration(
                    hintText: '••••••••',
                    prefixIcon: const Icon(Icons.lock_outline,
                        color: Color(0xFF94A3B8)),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _verPass ? Icons.visibility_off_outlined : Icons.visibility_outlined,
                        color: const Color(0xFF94A3B8),
                      ),
                      onPressed: () => setState(() => _verPass = !_verPass),
                    ),
                    border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(14)),
                    contentPadding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 16),
                  ),
                  onSubmitted: (_) => _login(),
                ),
                const SizedBox(height: 16),

                // Recordar sesión + recuperar
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Checkbox(
                          value: _recordar,
                          activeColor: const Color(0xFF4A7FD4),
                          onChanged: (v) =>
                              setState(() => _recordar = v ?? true),
                        ),
                        const Text('Recordarme',
                            style: TextStyle(fontSize: 14)),
                      ],
                    ),
                    TextButton(
                      onPressed: _recuperarPass,
                      child: const Text('¿Olvidaste la contraseña?',
                          style: TextStyle(
                              color: Color(0xFF4A7FD4), fontSize: 14)),
                    ),
                  ],
                ),
                const SizedBox(height: 24),

                // Botón login
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF4A7FD4),
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14)),
                      elevation: 0,
                    ),
                    child: _cargando
                        ? const SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                          color: Colors.white, strokeWidth: 2.5),
                    )
                        : const Text('Entrar',
                        style: TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w700)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// PANTALLA CARGA

class PantallaCarga extends StatefulWidget {
  const PantallaCarga({super.key});

  @override
  State<PantallaCarga> createState() => _PantallaCargaState();
}

class _PantallaCargaState extends State<PantallaCarga> {
  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final fichas = await FichasService.cargar();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => PantallaNiveles(fichas: fichas)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: Color(0xFFF5F7FF),
      body: Center(child: CircularProgressIndicator()),
    );
  }
}


// PANTALLA NIVELES

class PantallaNiveles extends StatefulWidget {
  final List<Ficha> fichas;
  const PantallaNiveles({super.key, required this.fichas});

  @override
  State<PantallaNiveles> createState() => _PantallaNivelesState();
}

class _PantallaNivelesState extends State<PantallaNiveles> {
  late List<Ficha> _fichas;

  @override
  void initState() {
    super.initState();
    _fichas = widget.fichas;
  }

  int _contarFichas(Nivel nivel) =>
      _fichas.where((f) => f.nivel == nivel).length;

  void _entrarNivel(Nivel nivel) async {
    final resultado = await Navigator.push<List<Ficha>>(
      context,
      MaterialPageRoute(
        builder: (_) => PantallaFichas(todasFichas: _fichas, nivel: nivel),
      ),
    );
    if (resultado != null) setState(() => _fichas = resultado);
  }

  void _abrirEditar() async {
    final resultado = await Navigator.push<List<Ficha>>(
      context,
      MaterialPageRoute(builder: (_) => PantallaEditar(fichas: _fichas)),
    );
    if (resultado != null) {
      setState(() => _fichas = resultado);
      await FichasService.guardar(_fichas);
    }
  }

  Future<void> _cerrarSesion() async {
    await FirebaseAuth.instance.signOut();
    if (!mounted) return;
    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const PantallaLogin()),
          (_) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    final esTablet = ancho >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.all(esTablet ? 48 : 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Fichas de Logopedia',
                          style: TextStyle(
                            fontSize: esTablet ? 34 : 26,
                            fontWeight: FontWeight.w700,
                            color: const Color(0xFF1E293B),
                          )),
                      const SizedBox(height: 4),
                      Text('Elige el nivel para comenzar',
                          style: TextStyle(
                            fontSize: esTablet ? 18 : 15,
                            color: const Color(0xFF94A3B8),
                          )),
                    ],
                  ),
                  Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.tune_rounded),
                        tooltip: 'Editar fichas',
                        iconSize: esTablet ? 30 : 26,
                        color: const Color(0xFF94A3B8),
                        onPressed: _abrirEditar,
                      ),
                      IconButton(
                        icon: const Icon(Icons.logout_rounded),
                        tooltip: 'Cerrar sesión',
                        iconSize: esTablet ? 28 : 24,
                        color: const Color(0xFF94A3B8),
                        onPressed: _cerrarSesion,
                      ),
                    ],
                  ),
                ],
              ),
              SizedBox(height: esTablet ? 56 : 40),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: Nivel.values.map((nivel) {
                    final count = _contarFichas(nivel);
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: _NivelCard(
                        nivel: nivel,
                        numFichas: count,
                        esTablet: esTablet,
                        onTap: count > 0 ? () => _entrarNivel(nivel) : null,
                      ),
                    );
                  }).toList(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// CARD NIVEL

class _NivelCard extends StatelessWidget {
  final Nivel nivel;
  final int numFichas;
  final bool esTablet;
  final VoidCallback? onTap;

  const _NivelCard({
    required this.nivel,
    required this.numFichas,
    required this.esTablet,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final color = nivel.color;
    final vacio = onTap == null;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedOpacity(
        opacity: vacio ? 0.45 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: Container(
          width: double.infinity,
          padding: EdgeInsets.symmetric(
            horizontal: esTablet ? 36 : 24,
            vertical: esTablet ? 32 : 24,
          ),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(22),
            border: Border.all(color: color.withOpacity(0.25), width: 2),
            boxShadow: [
              BoxShadow(
                color: color.withOpacity(0.10),
                blurRadius: 16,
                offset: const Offset(0, 6),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                width: esTablet ? 64 : 52,
                height: esTablet ? 64 : 52,
                decoration: BoxDecoration(
                  color: color.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(nivel.icono, color: color, size: esTablet ? 34 : 28),
              ),
              SizedBox(width: esTablet ? 24 : 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(nivel.nombre,
                        style: TextStyle(
                          fontSize: esTablet ? 24 : 20,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        )),
                    const SizedBox(height: 4),
                    Text(
                      vacio
                          ? 'Sin fichas asignadas'
                          : '$numFichas ${numFichas == 1 ? 'ficha' : 'fichas'}',
                      style: TextStyle(
                        fontSize: esTablet ? 16 : 14,
                        color: const Color(0xFF94A3B8),
                      ),
                    ),
                  ],
                ),
              ),
              if (!vacio)
                Icon(Icons.arrow_forward_ios_rounded,
                    color: color, size: esTablet ? 22 : 18),
            ],
          ),
        ),
      ),
    );
  }
}

// PANTALLA FICHAS

class PantallaFichas extends StatefulWidget {
  final List<Ficha> todasFichas;
  final Nivel nivel;

  const PantallaFichas({
    super.key,
    required this.todasFichas,
    required this.nivel,
  });

  @override
  State<PantallaFichas> createState() => _PantallaFichasState();
}

class _PantallaFichasState extends State<PantallaFichas> {
  late List<Ficha> _todasFichas;
  late List<Ficha> _fichasNivel;
  int _paginaActual = 0;

  @override
  void initState() {
    super.initState();
    _todasFichas = widget.todasFichas;
    _fichasNivel = _todasFichas.where((f) => f.nivel == widget.nivel).toList();
  }

  void _irPagina(int pagina) {
    setState(() {
      _paginaActual = pagina.clamp(0, _fichasNivel.length - 1);
    });
  }

  void _onItemsReordenados(List<String> nuevosItems) async {
    final fichaActual = _fichasNivel[_paginaActual];
    fichaActual.items = nuevosItems;
    final idxGlobal = _todasFichas.indexWhere(
            (f) => f.titulo == fichaActual.titulo && f.nivel == fichaActual.nivel);
    if (idxGlobal != -1) _todasFichas[idxGlobal].items = nuevosItems;
    setState(() {});
    await FichasService.guardar(_todasFichas);
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    final esTablet = ancho >= 600;
    final ficha = _fichasNivel[_paginaActual];
    final color = widget.nivel.color;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildCabecera(ficha, esTablet, color),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F4)),
            Expanded(
              child: _ItemsArrastrables(
                key: ValueKey('${ficha.titulo}_${_paginaActual}'),
                items: List.from(ficha.items),
                esTablet: esTablet,
                color: color,
                onReorder: _onItemsReordenados,
              ),
            ),
            _buildNavegacion(esTablet, color),
          ],
        ),
      ),
    );
  }

  Widget _buildCabecera(Ficha ficha, bool esTablet, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.arrow_back_ios_rounded),
            color: const Color(0xFF94A3B8),
            onPressed: () => Navigator.pop(context, _todasFichas),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(widget.nivel.nombre,
                style: TextStyle(
                    fontSize: 13, fontWeight: FontWeight.w600, color: color)),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(ficha.titulo,
                style: TextStyle(
                  fontSize: esTablet ? 22 : 18,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF1E293B),
                ),
                overflow: TextOverflow.ellipsis),
          ),
          Text('${_paginaActual + 1} / ${_fichasNivel.length}',
              style: const TextStyle(
                  fontSize: 14,
                  color: Color(0xFF94A3B8),
                  fontWeight: FontWeight.w500)),
        ],
      ),
    );
  }

  Widget _buildNavegacion(bool esTablet, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(
          horizontal: esTablet ? 40 : 24, vertical: esTablet ? 20 : 14),
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: Color(0xFFE2E8F4))),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _NavBtn(
            icono: Icons.arrow_back_ios_rounded,
            label: 'Anterior',
            activo: _paginaActual > 0,
            esTablet: esTablet,
            color: color,
            onTap: () => _irPagina(_paginaActual - 1),
          ),
          Row(
            children: List.generate(_fichasNivel.length, (i) {
              final activo = i == _paginaActual;
              return GestureDetector(
                onTap: () => _irPagina(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: activo ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: activo ? color : const Color(0xFFCDD9F0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          _NavBtn(
            icono: Icons.arrow_forward_ios_rounded,
            label: 'Siguiente',
            activo: _paginaActual < _fichasNivel.length - 1,
            esTablet: esTablet,
            color: color,
            onTap: () => _irPagina(_paginaActual + 1),
          ),
        ],
      ),
    );
  }
}

// ÍTEMS ARRASTRABLES CON PAGINACIÓN

class _ItemsArrastrables extends StatefulWidget {
  final List<String> items;
  final bool esTablet;
  final Color color;
  final void Function(List<String>) onReorder;

  const _ItemsArrastrables({
    super.key,
    required this.items,
    required this.esTablet,
    required this.color,
    required this.onReorder,
  });

  @override
  State<_ItemsArrastrables> createState() => _ItemsArrastrablesState();
}

class _ItemsArrastrablesState extends State<_ItemsArrastrables> {
  late List<String> _items;
  late PageController _pageController;
  int _paginaItems = 0;
  static const int _porPagina = 12;

  @override
  void initState() {
    super.initState();
    _items = List.from(widget.items);
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  int get _totalPaginas => (_items.length / _porPagina).ceil();

  void _onReorder(int pagina, int oldLocal, int newLocal) {
    final oldGlobal = pagina * _porPagina + oldLocal;
    final newGlobal = pagina * _porPagina + newLocal;
    setState(() {
      final item = _items.removeAt(oldGlobal);
      _items.insert(newGlobal, item);
    });
    HapticFeedback.lightImpact();
    widget.onReorder(_items);
  }

  @override
  Widget build(BuildContext context) {
    final int nItems = _items.length;
    final double tamLetra = widget.esTablet
        ? (nItems <= 5 ? 96 : nItems <= 10 ? 72 : 52)
        : (nItems <= 5 ? 64 : nItems <= 10 ? 48 : 36);

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: _totalPaginas,
            onPageChanged: (p) => setState(() => _paginaItems = p),
            itemBuilder: (context, pagina) {
              final inicio = pagina * _porPagina;
              final fin = (inicio + _porPagina).clamp(0, _items.length);
              final itemsPagina = _items.sublist(inicio, fin);

              return Padding(
                padding: EdgeInsets.all(widget.esTablet ? 32 : 20),
                child: _WrapArrastrable(
                  items: itemsPagina,
                  tamLetra: tamLetra,
                  color: widget.color,
                  esTablet: widget.esTablet,
                  onReorder: (oldLocal, newLocal) =>
                      _onReorder(pagina, oldLocal, newLocal),
                ),
              );
            },
          ),
        ),
        if (_totalPaginas > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // Flecha izquierda
                IconButton(
                  onPressed: _paginaItems > 0
                      ? () {
                    _pageController.previousPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                      : null,
                  icon: Icon(Icons.arrow_back_ios_rounded,
                      size: 18, color: _paginaItems > 0 ? widget.color : const Color(0xFFCDD9F0)),
                ),
                // Puntos indicadores
                ...List.generate(_totalPaginas, (i) {
                  final activo = i == _paginaItems;
                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: activo ? 20 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: activo ? widget.color : const Color(0xFFCDD9F0),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  );
                }),
                // Flecha derecha
                IconButton(
                  onPressed: _paginaItems < _totalPaginas - 1
                      ? () {
                    _pageController.nextPage(
                      duration: const Duration(milliseconds: 300),
                      curve: Curves.easeInOut,
                    );
                  }
                      : null,
                  icon: Icon(Icons.arrow_forward_ios_rounded,
                      size: 18,
                      color: _paginaItems < _totalPaginas - 1 ? widget.color : const Color(0xFFCDD9F0)),
                ),
              ],
            ),
          ),
      ],
    );
  }
}


// WRAP ARRASTRABLE

class _WrapArrastrable extends StatefulWidget {
  final List<String> items;
  final double tamLetra;
  final Color color;
  final bool esTablet;
  final void Function(int oldIndex, int newIndex) onReorder;

  const _WrapArrastrable({
    required this.items,
    required this.tamLetra,
    required this.color,
    required this.esTablet,
    required this.onReorder,
  });

  @override
  State<_WrapArrastrable> createState() => _WrapArrastrablesState();
}

class _WrapArrastrablesState extends State<_WrapArrastrable> {
  int? _draggingIndex;
  int? _hoverIndex;

  @override
  Widget build(BuildContext context) {
    final spacing = widget.esTablet ? 24.0 : 14.0;

    return Center(
      child: Wrap(
        spacing: spacing,
        runSpacing: spacing,
        alignment: WrapAlignment.center,
        runAlignment: WrapAlignment.center,
        children: List.generate(widget.items.length, (i) {
          final item = widget.items[i];
          final isDragging = _draggingIndex == i;
          final isHover = _hoverIndex == i && _draggingIndex != i;

          return LongPressDraggable<int>(
            data: i,
            delay: const Duration(milliseconds: 300),
            feedback: Material(
              color: Colors.transparent,
              child: _CardItem(
                texto: item,
                tamLetra: widget.tamLetra,
                color: widget.color,
                elevado: true,
                opacidad: 1.0,
              ),
            ),
            childWhenDragging: _CardItem(
              texto: item,
              tamLetra: widget.tamLetra,
              color: widget.color,
              elevado: false,
              opacidad: 0.3,
            ),
            onDragStarted: () {
              HapticFeedback.mediumImpact();
              setState(() => _draggingIndex = i);
            },
            onDragEnd: (_) => setState(() {
              _draggingIndex = null;
              _hoverIndex = null;
            }),
            child: DragTarget<int>(
              onWillAcceptWithDetails: (details) {
                setState(() => _hoverIndex = i);
                return details.data != i;
              },
              onLeave: (_) => setState(() => _hoverIndex = null),
              onAcceptWithDetails: (details) {
                setState(() => _hoverIndex = null);
                widget.onReorder(details.data, i);
              },
              builder: (context, candidateData, rejectedData) {
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 150),
                  transform: isHover
                      ? (Matrix4.identity()..scale(1.08))
                      : Matrix4.identity(),
                  child: _CardItem(
                    texto: item,
                    tamLetra: widget.tamLetra,
                    color: widget.color,
                    elevado: isHover,
                    opacidad: isDragging ? 0.3 : 1.0,
                  ),
                );
              },
            ),
          );
        }),
      ),
    );
  }
}

// CARD INDIVIDUAL

class _CardItem extends StatelessWidget {
  final String texto;
  final double tamLetra;
  final Color color;
  final bool elevado;
  final double opacidad;

  const _CardItem({
    required this.texto,
    required this.tamLetra,
    required this.color,
    required this.elevado,
    required this.opacidad,
  });

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: opacidad,
      duration: const Duration(milliseconds: 150),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: elevado ? color : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: elevado
                  ? color.withOpacity(0.4)
                  : const Color(0xFF94A3B8).withOpacity(0.15),
              blurRadius: elevado ? 20 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: tamLetra,
            fontWeight: FontWeight.w700,
            color: elevado ? Colors.white : const Color(0xFF1E293B),
            letterSpacing: 1.5,
          ),
        ),
      ),
    );
  }
}

// BOTÓN NAVEGACIÓN

class _NavBtn extends StatelessWidget {
  final IconData icono;
  final String label;
  final bool activo;
  final bool esTablet;
  final Color color;
  final VoidCallback onTap;

  const _NavBtn({
    required this.icono,
    required this.label,
    required this.activo,
    required this.esTablet,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: activo ? onTap : null,
      child: AnimatedOpacity(
        opacity: activo ? 1.0 : 0.3,
        duration: const Duration(milliseconds: 200),
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: esTablet ? 20 : 14, vertical: esTablet ? 14 : 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              if (icono == Icons.arrow_back_ios_rounded)
                Icon(icono, size: esTablet ? 20 : 16, color: color),
              Text(label,
                  style: TextStyle(
                    fontSize: esTablet ? 16 : 14,
                    fontWeight: FontWeight.w600,
                    color: color,
                  )),
              if (icono == Icons.arrow_forward_ios_rounded)
                Icon(icono, size: esTablet ? 20 : 16, color: color),
            ],
          ),
        ),
      ),
    );
  }
}

// PANTALLA EDITAR

class PantallaEditar extends StatefulWidget {
  final List<Ficha> fichas;
  const PantallaEditar({super.key, required this.fichas});

  @override
  State<PantallaEditar> createState() => _PantallaEditarState();
}

class _PantallaEditarState extends State<PantallaEditar> {
  late List<Ficha> _fichas;

  @override
  void initState() {
    super.initState();
    _fichas = widget.fichas
        .map((f) => Ficha(titulo: f.titulo, items: List.from(f.items), nivel: f.nivel))
        .toList();
  }

  void _agregarFicha() async {
    final nueva = await _mostrarDialogo(Ficha(titulo: '', items: [], nivel: Nivel.inicio));
    if (nueva != null) setState(() => _fichas.add(nueva));
  }

  void _editarFicha(int index) async {
    final editada = await _mostrarDialogo(_fichas[index]);
    if (editada != null) setState(() => _fichas[index] = editada);
  }

  void _eliminarFicha(int index) {
    if (_fichas.length <= 1) return;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('¿Eliminar ficha?'),
        content: Text('Se eliminará "${_fichas[index].titulo}" permanentemente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () {
              setState(() => _fichas.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Future<Ficha?> _mostrarDialogo(Ficha ficha) {
    return showDialog<Ficha>(
      context: context,
      builder: (_) => _DialogoFicha(ficha: ficha),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FF),
        elevation: 0,
        surfaceTintColor: Colors.transparent,
        title: const Text('Editar fichas',
            style: TextStyle(fontWeight: FontWeight.w600)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: TextButton(
              onPressed: () => Navigator.pop(context, _fichas),
              child: const Text('Guardar',
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.w700,
                      color: Color(0xFF4A7FD4))),
            ),
          ),
        ],
      ),
      body: ReorderableListView.builder(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 100),
        itemCount: _fichas.length,
        onReorder: (oldIndex, newIndex) {
          setState(() {
            if (newIndex > oldIndex) newIndex--;
            final item = _fichas.removeAt(oldIndex);
            _fichas.insert(newIndex, item);
          });
        },
        itemBuilder: (context, i) {
          final ficha = _fichas[i];
          final color = ficha.nivel.color;
          return Card(
            key: ValueKey('ficha_$i'),
            margin: const EdgeInsets.symmetric(vertical: 6),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
            elevation: 0,
            color: Colors.white,
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: const Icon(Icons.drag_handle_rounded,
                  color: Color(0xFFB0BDD6), size: 26),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(ficha.nivel.nombre,
                        style: TextStyle(
                            fontSize: 12, fontWeight: FontWeight.w600, color: color)),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(ficha.titulo,
                        style: const TextStyle(
                            fontSize: 17, fontWeight: FontWeight.w600)),
                  ),
                ],
              ),
              subtitle: Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  ficha.items.join('  ·  '),
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(color: Color(0xFF94A3B8)),
                ),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.edit_outlined, color: Color(0xFF4A7FD4)),
                    onPressed: () => _editarFicha(i),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded,
                        color: _fichas.length > 1 ? Colors.red[300] : const Color(0xFFCDD9F0)),
                    onPressed: () => _eliminarFicha(i),
                  ),
                ],
              ),
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _agregarFicha,
        backgroundColor: const Color(0xFF4A7FD4),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Nueva ficha', style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

// DIÁLOGO FICHA

class _DialogoFicha extends StatefulWidget {
  final Ficha ficha;
  const _DialogoFicha({required this.ficha});

  @override
  State<_DialogoFicha> createState() => _DialogoFichaState();
}

class _DialogoFichaState extends State<_DialogoFicha> {
  late TextEditingController _tituloCtrl;
  late TextEditingController _itemsCtrl;
  late Nivel _nivelSeleccionado;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tituloCtrl = TextEditingController(text: widget.ficha.titulo);
    _itemsCtrl = TextEditingController(text: widget.ficha.items.join(' '));
    _nivelSeleccionado = widget.ficha.nivel;
  }

  @override
  void dispose() {
    _tituloCtrl.dispose();
    _itemsCtrl.dispose();
    super.dispose();
  }

  void _guardar() {
    final titulo = _tituloCtrl.text.trim();
    final items = _itemsCtrl.text
        .trim()
        .split(RegExp(r'\s+'))
        .where((s) => s.isNotEmpty)
        .toList();
    if (titulo.isEmpty) {
      setState(() => _error = 'El título no puede estar vacío.');
      return;
    }
    if (items.isEmpty) {
      setState(() => _error = 'Añade al menos una palabra o sílaba.');
      return;
    }
    Navigator.pop(context, Ficha(titulo: titulo, items: items, nivel: _nivelSeleccionado));
  }

  @override
  Widget build(BuildContext context) {
    final esNueva = widget.ficha.titulo.isEmpty;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(esNueva ? 'Nueva ficha' : 'Editar ficha'),
      content: SizedBox(
        width: 520,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error != null) ...[
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                      color: Colors.red[50], borderRadius: BorderRadius.circular(10)),
                  child: Text(_error!,
                      style: const TextStyle(color: Colors.red, fontSize: 14)),
                ),
                const SizedBox(height: 14),
              ],
              const Text('Nivel de dificultad',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 10),
              Row(
                children: Nivel.values.map((n) {
                  final sel = _nivelSeleccionado == n;
                  return Expanded(
                    child: GestureDetector(
                      onTap: () => setState(() => _nivelSeleccionado = n),
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 150),
                        margin: const EdgeInsets.only(right: 8),
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        decoration: BoxDecoration(
                          color: sel ? n.color.withOpacity(0.15) : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: sel ? n.color : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(n.icono, color: sel ? n.color : Colors.grey, size: 22),
                            const SizedBox(height: 4),
                            Text(n.nombre,
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: sel ? n.color : Colors.grey,
                                ),
                                textAlign: TextAlign.center),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Título',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              TextField(
                controller: _tituloCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Ej: Vocales, Sílabas con M…',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Palabras / sílabas',
                  style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 4),
              const Text('Separa cada elemento con un espacio.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8))),
              const SizedBox(height: 8),
              TextField(
                controller: _itemsCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'ma me mi mo mu pa pe…',
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar', style: TextStyle(color: Color(0xFF94A3B8))),
        ),
        ElevatedButton(
          onPressed: _guardar,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4A7FD4),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          child: const Text('Guardar',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        ),
      ],
    );
  }
}