import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';


// ENTRADA

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LogopediaApp());
}


// CONSTANTES DE NIVEL

enum Nivel { inicio, medio, conversacion }

extension NivelExt on Nivel {
  String get nombre {
    switch (this) {
      case Nivel.inicio:
        return 'Inicio';
      case Nivel.medio:
        return 'Medio';
      case Nivel.conversacion:
        return 'Conversación';
    }
  }

  String get key {
    switch (this) {
      case Nivel.inicio:
        return 'inicio';
      case Nivel.medio:
        return 'medio';
      case Nivel.conversacion:
        return 'conversacion';
    }
  }

  IconData get icono {
    switch (this) {
      case Nivel.inicio:
        return Icons.star_outline_rounded;
      case Nivel.medio:
        return Icons.auto_graph_rounded;
      case Nivel.conversacion:
        return Icons.forum_outlined;
    }
  }

  Color get color {
    switch (this) {
      case Nivel.inicio:
        return const Color(0xFF4CAF82);
      case Nivel.medio:
        return const Color(0xFF4A7FD4);
      case Nivel.conversacion:
        return const Color(0xFFE07B4F);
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

// FICHAS POR DEFECTO

List<Ficha> get fichasDefault => [
  Ficha(titulo: 'Vocales', items: ['a', 'e', 'i', 'o', 'u'], nivel: Nivel.inicio),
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
    titulo: 'Monosílabas',
    nivel: Nivel.medio,
    items: [
      'ma', 'me', 'mi', 'mo', 'mu',
      'pa', 'pe', 'pi', 'po', 'pu',
      'sa', 'se', 'si', 'so', 'su',
      'la', 'le', 'li', 'lo', 'lu',
      'ta', 'te', 'ti', 'to', 'tu',
      'na', 'ne', 'ni', 'no', 'nu',
    ],
  ),
  Ficha(
    titulo: 'Frases simples',
    nivel: Nivel.conversacion,
    items: ['hola', 'gracias', 'sí', 'no', 'agua', 'ayuda'],
  ),
];

// SERVICIO FIRESTORE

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
      home: const PantallaCarga(),
    );
  }
}

// PANTALLA CARGA INICIAL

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
      MaterialPageRoute(
        builder: (_) => PantallaNiveles(fichas: fichas),
      ),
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

// PANTALLA SELECCIÓN DE NIVEL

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
        builder: (_) => PantallaFichas(
          todasFichas: _fichas,
          nivel: nivel,
        ),
      ),
    );
    if (resultado != null) {
      setState(() => _fichas = resultado);
    }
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
                      Text(
                        'Fichas de Logopedia',
                        style: TextStyle(
                          fontSize: esTablet ? 34 : 26,
                          fontWeight: FontWeight.w700,
                          color: const Color(0xFF1E293B),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Elige el nivel para comenzar',
                        style: TextStyle(
                          fontSize: esTablet ? 18 : 15,
                          color: const Color(0xFF94A3B8),
                        ),
                      ),
                    ],
                  ),
                  IconButton(
                    icon: const Icon(Icons.tune_rounded),
                    tooltip: 'Editar fichas',
                    iconSize: esTablet ? 30 : 26,
                    color: const Color(0xFF94A3B8),
                    onPressed: _abrirEditar,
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

// CARD DE NIVEL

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
                child: Icon(nivel.icono,
                    color: color, size: esTablet ? 34 : 28),
              ),
              SizedBox(width: esTablet ? 24 : 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      nivel.nombre,
                      style: TextStyle(
                        fontSize: esTablet ? 24 : 20,
                        fontWeight: FontWeight.w700,
                        color: const Color(0xFF1E293B),
                      ),
                    ),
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

// PANTALLA FICHAS (por nivel)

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
    _fichasNivel =
        _todasFichas.where((f) => f.nivel == widget.nivel).toList();
  }

  void _irPagina(int pagina) {
    setState(() {
      _paginaActual = pagina.clamp(0, _fichasNivel.length - 1);
    });
  }

  // Cuando se reordena desde dentro de la ficha, actualizamos la lista global
  void _onItemsReordenados(List<String> nuevosItems) async {
    final fichaActual = _fichasNivel[_paginaActual];
    fichaActual.items = nuevosItems;

    // Actualizar en la lista global
    final idxGlobal = _todasFichas.indexWhere((f) =>
    f.titulo == fichaActual.titulo && f.nivel == fichaActual.nivel);
    if (idxGlobal != -1) {
      _todasFichas[idxGlobal].items = nuevosItems;
    }

    setState(() {});
    await FichasService.guardar(_todasFichas);
  }

  @override
  Widget build(BuildContext context) {
    final ancho = MediaQuery.of(context).size.width;
    final esTablet = ancho >= 600;
    final ficha = _fichasNivel[_paginaActual];
    final color = widget.nivel.color;

    return PopScope(
      onPopInvoked: (_) {},
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F7FF),
        body: SafeArea(
          child: Column(
            children: [
              _buildCabecera(ficha, esTablet, color),
              const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F4)),
              Expanded(
                child: _ItemsArrastrables(
                  key: ValueKey('${ficha.titulo}_${ficha.items.length}'),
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
            padding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
            decoration: BoxDecoration(
              color: color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(10),
            ),
            child: Text(
              widget.nivel.nombre,
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: color),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              ficha.titulo,
              style: TextStyle(
                fontSize: esTablet ? 22 : 18,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
              ),
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Text(
            '${_paginaActual + 1} / ${_fichasNivel.length}',
            style: const TextStyle(
                fontSize: 14,
                color: Color(0xFF94A3B8),
                fontWeight: FontWeight.w500),
          ),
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

// ÍTEMS ARRASTRABLES CON PAGINACIÓN (12 por página)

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

  int _idxGlobal(int pagina, int idxLocal) => pagina * _porPagina + idxLocal;

  void _onReorder(int pagina, int oldLocal, int newLocal) {
    final oldGlobal = _idxGlobal(pagina, oldLocal);
    final newGlobal = _idxGlobal(pagina, newLocal);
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
              children: List.generate(_totalPaginas, (i) {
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
            ),
          ),
      ],
    );
  }
}

//ARRASTRABLE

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

// BOTÓN DE NAVEGACIÓN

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
              horizontal: esTablet ? 20 : 14,
              vertical: esTablet ? 14 : 10),
          decoration: BoxDecoration(
            color: color.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              if (icono == Icons.arrow_back_ios_rounded)
                Icon(icono, size: esTablet ? 20 : 16, color: color),
              Text(
                label,
                style: TextStyle(
                  fontSize: esTablet ? 16 : 14,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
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
        .map((f) =>
        Ficha(titulo: f.titulo, items: List.from(f.items), nivel: f.nivel))
        .toList();
  }

  void _agregarFicha() async {
    final nueva =
    await _mostrarDialogo(Ficha(titulo: '', items: [], nivel: Nivel.inicio));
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
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
        title: const Text('¿Eliminar ficha?'),
        content: Text(
            'Se eliminará "${_fichas[index].titulo}" permanentemente.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: Color(0xFF94A3B8))),
          ),
          TextButton(
            onPressed: () {
              setState(() => _fichas.removeAt(index));
              Navigator.pop(context);
            },
            child: const Text('Eliminar',
                style: TextStyle(color: Colors.red)),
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
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            elevation: 0,
            color: Colors.white,
            child: ListTile(
              contentPadding:
              const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              leading: const Icon(Icons.drag_handle_rounded,
                  color: Color(0xFFB0BDD6), size: 26),
              title: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: color.withOpacity(0.12),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      ficha.nivel.nombre,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: color),
                    ),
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
                    icon: const Icon(Icons.edit_outlined,
                        color: Color(0xFF4A7FD4)),
                    onPressed: () => _editarFicha(i),
                    tooltip: 'Editar',
                  ),
                  IconButton(
                    icon: Icon(Icons.delete_outline_rounded,
                        color: _fichas.length > 1
                            ? Colors.red[300]
                            : const Color(0xFFCDD9F0)),
                    onPressed: () => _eliminarFicha(i),
                    tooltip: 'Eliminar',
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
        label: const Text('Nueva ficha',
            style: TextStyle(fontWeight: FontWeight.w600)),
      ),
    );
  }
}

//CREAR / EDITAR FICHA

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
    Navigator.pop(
        context, Ficha(titulo: titulo, items: items, nivel: _nivelSeleccionado));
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
                  padding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 10),
                  decoration: BoxDecoration(
                    color: Colors.red[50],
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(_error!,
                      style:
                      const TextStyle(color: Colors.red, fontSize: 14)),
                ),
                const SizedBox(height: 14),
              ],
              const Text('Nivel de dificultad',
                  style:
                  TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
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
                          color: sel
                              ? n.color.withOpacity(0.15)
                              : Colors.grey[100],
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: sel ? n.color : Colors.transparent,
                            width: 2,
                          ),
                        ),
                        child: Column(
                          children: [
                            Icon(n.icono,
                                color: sel ? n.color : Colors.grey,
                                size: 22),
                            const SizedBox(height: 4),
                            Text(
                              n.nombre,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                                color: sel ? n.color : Colors.grey,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
              const SizedBox(height: 20),
              const Text('Título',
                  style:
                  TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 8),
              TextField(
                controller: _tituloCtrl,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: 'Ej: Vocales, Sílabas con M…',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14, vertical: 14),
                ),
              ),
              const SizedBox(height: 20),
              const Text('Palabras / sílabas',
                  style:
                  TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
              const SizedBox(height: 4),
              const Text(
                'Separa cada elemento con un espacio.',
                style:
                TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _itemsCtrl,
                maxLines: 4,
                decoration: InputDecoration(
                  hintText: 'ma me mi mo mu pa pe…',
                  border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12)),
                  contentPadding: const EdgeInsets.all(14),
                ),
              ),
            ],
          ),
        ),
      ),
      actionsPadding:
      const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar',
              style: TextStyle(color: Color(0xFF94A3B8))),
        ),
        ElevatedButton(
          onPressed: _guardar,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4A7FD4),
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 14),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12)),
            elevation: 0,
          ),
          child: const Text('Guardar',
              style: TextStyle(fontWeight: FontWeight.w600, fontSize: 16)),
        ),
      ],
    );
  }
}