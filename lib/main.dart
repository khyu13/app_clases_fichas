import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  runApp(const LogopediaApp());
}

// MODELO

class Ficha {
  String titulo;
  List<String> items;

  Ficha({required this.titulo, required this.items});

  Map<String, dynamic> toJson() => {'titulo': titulo, 'items': items};

  factory Ficha.fromJson(Map<String, dynamic> json) => Ficha(
    titulo: json['titulo'] as String,
    items: List<String>.from(json['items'] as List),
  );
}

// FICHAS POR DEFECTO

List<Ficha> get fichasDefault => [
  Ficha(titulo: 'Vocales', items: ['a', 'e', 'i', 'o', 'u']),
  Ficha(
    titulo: 'Combinaciones de vocales',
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
    items: [
      'ma', 'me', 'mi', 'mo', 'mu',
      'pa', 'pe', 'pi', 'po', 'pu',
      'sa', 'se', 'si', 'so', 'su',
      'la', 'le', 'li', 'lo', 'lu',
      'ta', 'te', 'ti', 'to', 'tu',
      'na', 'ne', 'ni', 'no', 'nu',
    ],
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
      home: const PantallaFichas(),
    );
  }
}

// PANTALLA PRINCIPAL

class PantallaFichas extends StatefulWidget {
  const PantallaFichas({super.key});

  @override
  State<PantallaFichas> createState() => _PantallaFichasState();
}

class _PantallaFichasState extends State<PantallaFichas> {
  List<Ficha> _fichas = [];
  int _paginaActual = 0;
  String? _itemSeleccionado;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarFichas();
  }

  Future<void> _cargarFichas() async {
    final fichas = await FichasService.cargar();
    setState(() {
      _fichas = fichas;
      _cargando = false;
    });
  }

  Future<void> _guardarFichas() async {
    await FichasService.guardar(_fichas);
  }

  void _irPagina(int pagina) {
    setState(() {
      _paginaActual = pagina.clamp(0, _fichas.length - 1);
      _itemSeleccionado = null;
    });
  }

  void _seleccionar(String item) {
    setState(() {
      _itemSeleccionado = (_itemSeleccionado == item) ? null : item;
    });
  }

  void _abrirEditar() async {
    final resultado = await Navigator.push<List<Ficha>>(
      context,
      MaterialPageRoute(builder: (_) => PantallaEditar(fichas: _fichas)),
    );
    if (resultado != null) {
      setState(() {
        _fichas = resultado;
        _paginaActual = _paginaActual.clamp(0, _fichas.length - 1);
        _itemSeleccionado = null;
      });
      await _guardarFichas();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_cargando) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final ficha = _fichas[_paginaActual];
    final ancho = MediaQuery.of(context).size.width;
    final esTablet = ancho >= 600;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      body: SafeArea(
        child: Column(
          children: [
            _buildCabecera(ficha, esTablet),
            const Divider(height: 1, thickness: 1, color: Color(0xFFE2E8F4)),
            Expanded(
              child: _ItemsConPaginacion(
                ficha: ficha,
                esTablet: esTablet,
                itemSeleccionado: _itemSeleccionado,
                onSeleccionar: _seleccionar,
              ),
            ),
            _buildNavegacion(esTablet),
          ],
        ),
      ),
    );
  }

  Widget _buildCabecera(Ficha ficha, bool esTablet) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Text(
              ficha.titulo,
              style: TextStyle(
                fontSize: esTablet ? 26 : 20,
                fontWeight: FontWeight.w600,
                color: const Color(0xFF1E293B),
                letterSpacing: 0.3,
              ),
            ),
          ),
          Text(
            '${_paginaActual + 1} / ${_fichas.length}',
            style: TextStyle(
              fontSize: esTablet ? 18 : 15,
              color: const Color(0xFF94A3B8),
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            icon: const Icon(Icons.tune_rounded),
            tooltip: 'Editar fichas',
            color: const Color(0xFF94A3B8),
            iconSize: esTablet ? 28 : 24,
            onPressed: _abrirEditar,
          ),
        ],
      ),
    );
  }

  Widget _buildNavegacion(bool esTablet) {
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
            onTap: () => _irPagina(_paginaActual - 1),
          ),
          Row(
            children: List.generate(_fichas.length, (i) {
              final activo = i == _paginaActual;
              return GestureDetector(
                onTap: () => _irPagina(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: activo ? 24 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: activo
                        ? const Color(0xFF4A7FD4)
                        : const Color(0xFFCDD9F0),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              );
            }),
          ),
          _NavBtn(
            icono: Icons.arrow_forward_ios_rounded,
            label: 'Siguiente',
            activo: _paginaActual < _fichas.length - 1,
            esTablet: esTablet,
            onTap: () => _irPagina(_paginaActual + 1),
          ),
        ],
      ),
    );
  }
}


// ÍTEMS CON PAGINACIÓN (12 por página) + DESLIZAR

class _ItemsConPaginacion extends StatefulWidget {
  final Ficha ficha;
  final bool esTablet;
  final String? itemSeleccionado;
  final void Function(String) onSeleccionar;

  const _ItemsConPaginacion({
    required this.ficha,
    required this.esTablet,
    required this.itemSeleccionado,
    required this.onSeleccionar,
  });

  @override
  State<_ItemsConPaginacion> createState() => _ItemsConPaginacionState();
}

class _ItemsConPaginacionState extends State<_ItemsConPaginacion> {
  late PageController _pageController;
  int _paginaItems = 0;

  static const int _porPagina = 12;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void didUpdateWidget(_ItemsConPaginacion oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.ficha != widget.ficha) {
      _paginaItems = 0;
      _pageController.jumpToPage(0);
    }
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final List<String> items = widget.ficha.items;
    final int totalPaginas = (items.length / _porPagina).ceil();

    final int nItems = items.length;
    final double tamLetra = widget.esTablet
        ? (nItems <= 5 ? 96 : nItems <= 10 ? 72 : 52)
        : (nItems <= 5 ? 64 : nItems <= 10 ? 48 : 36);

    return Column(
      children: [
        Expanded(
          child: PageView.builder(
            controller: _pageController,
            itemCount: totalPaginas,
            onPageChanged: (p) => setState(() => _paginaItems = p),
            itemBuilder: (context, pagina) {
              final inicio = pagina * _porPagina;
              final fin = (inicio + _porPagina).clamp(0, items.length);
              final itemsPagina = items.sublist(inicio, fin);

              return Center(
                child: Padding(
                  padding: EdgeInsets.all(widget.esTablet ? 48 : 24),
                  child: Wrap(
                    spacing: widget.esTablet ? 28 : 16,
                    runSpacing: widget.esTablet ? 28 : 16,
                    alignment: WrapAlignment.center,
                    runAlignment: WrapAlignment.center,
                    children: itemsPagina.map((item) {
                      final seleccionado = widget.itemSeleccionado == item;
                      return _ItemCard(
                        texto: item,
                        seleccionado: seleccionado,
                        tamLetra: tamLetra,
                        onTap: () => widget.onSeleccionar(item),
                      );
                    }).toList(),
                  ),
                ),
              );
            },
          ),
        ),
        // Indicadores solo si hay más de 1 página
        if (totalPaginas > 1)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(totalPaginas, (i) {
                final activo = i == _paginaItems;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  width: activo ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: activo
                        ? const Color(0xFF4A7FD4)
                        : const Color(0xFFCDD9F0),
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

// CARD DE ÍTEM

class _ItemCard extends StatelessWidget {
  final String texto;
  final bool seleccionado;
  final double tamLetra;
  final VoidCallback onTap;

  const _ItemCard({
    required this.texto,
    required this.seleccionado,
    required this.tamLetra,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        decoration: BoxDecoration(
          color: seleccionado ? const Color(0xFF4A7FD4) : Colors.white,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: seleccionado
                  ? const Color(0xFF4A7FD4).withOpacity(0.35)
                  : const Color(0xFF94A3B8).withOpacity(0.15),
              blurRadius: seleccionado ? 14 : 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: tamLetra,
            fontWeight: FontWeight.w700,
            color: seleccionado ? Colors.white : const Color(0xFF1E293B),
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
  final VoidCallback onTap;

  const _NavBtn({
    required this.icono,
    required this.label,
    required this.activo,
    required this.esTablet,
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
            color: const Color(0xFFEEF2FC),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            children: [
              if (icono == Icons.arrow_back_ios_rounded)
                Icon(icono,
                    size: esTablet ? 20 : 16,
                    color: const Color(0xFF4A7FD4)),
              Text(
                label,
                style: TextStyle(
                  fontSize: esTablet ? 16 : 14,
                  fontWeight: FontWeight.w600,
                  color: const Color(0xFF4A7FD4),
                ),
              ),
              if (icono == Icons.arrow_forward_ios_rounded)
                Icon(icono,
                    size: esTablet ? 20 : 16,
                    color: const Color(0xFF4A7FD4)),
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
        .map((f) => Ficha(titulo: f.titulo, items: List.from(f.items)))
        .toList();
  }

  void _agregarFicha() async {
    final nueva = await _mostrarDialogo(Ficha(titulo: '', items: []));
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
              title: Text(ficha.titulo,
                  style: const TextStyle(
                      fontSize: 19, fontWeight: FontWeight.w600)),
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

// CREAR / EDITAR FICHA

class _DialogoFicha extends StatefulWidget {
  final Ficha ficha;
  const _DialogoFicha({required this.ficha});

  @override
  State<_DialogoFicha> createState() => _DialogoFichaState();
}

class _DialogoFichaState extends State<_DialogoFicha> {
  late TextEditingController _tituloCtrl;
  late TextEditingController _itemsCtrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _tituloCtrl = TextEditingController(text: widget.ficha.titulo);
    _itemsCtrl = TextEditingController(text: widget.ficha.items.join(' '));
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
    Navigator.pop(context, Ficha(titulo: titulo, items: items));
  }

  @override
  Widget build(BuildContext context) {
    final esNueva = widget.ficha.titulo.isEmpty;
    return AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      title: Text(esNueva ? 'Nueva ficha' : 'Editar ficha'),
      content: SizedBox(
        width: 520,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (_error != null) ...[
              Container(
                padding:
                const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                decoration: BoxDecoration(
                  color: Colors.red[50],
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(_error!,
                    style: const TextStyle(color: Colors.red, fontSize: 14)),
              ),
              const SizedBox(height: 14),
            ],
            const Text('Título',
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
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
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 15)),
            const SizedBox(height: 4),
            const Text(
              'Separa cada elemento con un espacio.',
              style: TextStyle(fontSize: 13, color: Color(0xFF94A3B8)),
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