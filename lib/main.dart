import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

void main() {
  runApp(const MeuBolsoApp());
}

class MeuBolsoApp extends StatelessWidget {
  const MeuBolsoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Meu Bolso',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.green),
        useMaterial3: true,
      ),
      home: const TelaInicialControle(),
    );
  }
}

class ItemFixo {
  final String id;
  String descricao;
  double valor;
  int diaDoMes;
  bool isEntrada;
  List<String> mesesAplicados; // formato "YYYY-MM"

  ItemFixo({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.diaDoMes,
    required this.isEntrada,
    List<String>? mesesAplicados,
  }) : mesesAplicados = mesesAplicados ?? [];

  bool foiAplicadoNoMes(DateTime ref) {
    final chave = '${ref.year}-${ref.month.toString().padLeft(2, '0')}';
    return mesesAplicados.contains(chave);
  }

  void marcarAplicadoNoMes(DateTime ref) {
    final chave = '${ref.year}-${ref.month.toString().padLeft(2, '0')}';
    if (!mesesAplicados.contains(chave)) {
      mesesAplicados.add(chave);
    }
  }

  DateTime dataNoMes(DateTime ref) {
    final ultimoDia = DateTime(ref.year, ref.month + 1, 0).day;
    final diaValido = diaDoMes > ultimoDia ? ultimoDia : diaDoMes;
    return DateTime(ref.year, ref.month, diaValido);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'descricao': descricao,
        'valor': valor,
        'diaDoMes': diaDoMes,
        'isEntrada': isEntrada,
        'mesesAplicados': mesesAplicados,
      };

  factory ItemFixo.fromJson(Map<String, dynamic> json) => ItemFixo(
        id: json['id'] as String,
        descricao: json['descricao'] as String,
        valor: (json['valor'] as num).toDouble(),
        diaDoMes: json['diaDoMes'] as int? ?? 1,
        isEntrada: json['isEntrada'] as bool? ?? true,
        mesesAplicados: (json['mesesAplicados'] as List?)?.cast<String>() ?? [],
      );
}

class GastoPontual {
  final String id;
  String descricao;
  double valor;
  DateTime data;
  bool aplicadoNoSaldo;

  GastoPontual({
    required this.id,
    required this.descricao,
    required this.valor,
    required this.data,
    this.aplicadoNoSaldo = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'descricao': descricao,
        'valor': valor,
        'data': data.toIso8601String(),
        'aplicadoNoSaldo': aplicadoNoSaldo,
      };

  factory GastoPontual.fromJson(Map<String, dynamic> json) => GastoPontual(
        id: json['id'] as String,
        descricao: json['descricao'] as String,
        valor: (json['valor'] as num).toDouble(),
        data: DateTime.parse(json['data'] as String),
        aplicadoNoSaldo: json['aplicadoNoSaldo'] as bool? ?? false,
      );
}

class CompraParcelada {
  final String id;
  String titulo;
  double valorTotal;
  int totalParcelas;
  DateTime mesInicio;
  int diaCobranca;
  List<String> mesesDescontados; // formato "YYYY-MM"

  CompraParcelada({
    required this.id,
    required this.titulo,
    required this.valorTotal,
    required this.totalParcelas,
    required this.mesInicio,
    this.diaCobranca = 10,
    List<String>? mesesDescontados,
  }) : mesesDescontados = mesesDescontados ?? [];

  double get valorParcela => totalParcelas > 0 ? valorTotal / totalParcelas : valorTotal;

  DateTime get mesTermino {
    final totalMeses = (mesInicio.year * 12 + (mesInicio.month - 1)) + (totalParcelas - 1);
    return DateTime(totalMeses ~/ 12, (totalMeses % 12) + 1, 1);
  }

  bool estaAtivaNoMes(DateTime ref) {
    final refIdx = ref.year * 12 + (ref.month - 1);
    final iniIdx = mesInicio.year * 12 + (mesInicio.month - 1);
    final fimIdx = mesTermino.year * 12 + (mesTermino.month - 1);
    return refIdx >= iniIdx && refIdx <= fimIdx;
  }

  int parcelaAtualNoMes(DateTime ref) {
    final refIdx = ref.year * 12 + (ref.month - 1);
    final iniIdx = mesInicio.year * 12 + (mesInicio.month - 1);
    return (refIdx - iniIdx) + 1;
  }

  bool foiDescontadaNoMes(DateTime ref) {
    final chave = '${ref.year}-${ref.month.toString().padLeft(2, '0')}';
    return mesesDescontados.contains(chave);
  }

  void marcarDescontadaNoMes(DateTime ref) {
    final chave = '${ref.year}-${ref.month.toString().padLeft(2, '0')}';
    if (!mesesDescontados.contains(chave)) {
      mesesDescontados.add(chave);
    }
  }

  DateTime dataCobrancaNoMes(DateTime ref) {
    final ultimoDia = DateTime(ref.year, ref.month + 1, 0).day;
    final diaValido = diaCobranca > ultimoDia ? ultimoDia : diaCobranca;
    return DateTime(ref.year, ref.month, diaValido);
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'titulo': titulo,
        'valorTotal': valorTotal,
        'totalParcelas': totalParcelas,
        'mesInicio': mesInicio.toIso8601String(),
        'diaCobranca': diaCobranca,
        'mesesDescontados': mesesDescontados,
      };

  factory CompraParcelada.fromJson(Map<String, dynamic> json) => CompraParcelada(
        id: json['id'] as String,
        titulo: json['titulo'] as String,
        valorTotal: (json['valorTotal'] as num).toDouble(),
        totalParcelas: json['totalParcelas'] as int,
        mesInicio: DateTime.parse(json['mesInicio'] as String),
        diaCobranca: json['diaCobranca'] as int? ?? 10,
        mesesDescontados: (json['mesesDescontados'] as List?)?.cast<String>() ?? [],
      );
}

class Cofrinho {
  final String id;
  String nomeObjetivo;
  double valorGuardado;

  Cofrinho({
    required this.id,
    required this.nomeObjetivo,
    this.valorGuardado = 0,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'nomeObjetivo': nomeObjetivo,
        'valorGuardado': valorGuardado,
      };

  factory Cofrinho.fromJson(Map<String, dynamic> json) => Cofrinho(
        id: json['id'] as String,
        nomeObjetivo: json['nomeObjetivo'] as String,
        valorGuardado: (json['valorGuardado'] as num?)?.toDouble() ?? 0,
      );
}

String fmtMoeda(double v) {
  final sinal = v < 0 ? '- ' : '';
  final s = v.abs().toStringAsFixed(2).replaceAll('.', ',');
  return '${sinal}R\$ $s';
}

String fmtData(DateTime d) {
  final dia = d.day.toString().padLeft(2, '0');
  final mes = d.month.toString().padLeft(2, '0');
  return '$dia/$mes/${d.year}';
}

String fmtMesAno(DateTime d) {
  final mes = d.month.toString().padLeft(2, '0');
  return '$mes/${d.year}';
}

DateTime soData(DateTime d) => DateTime(d.year, d.month, d.day);

double? lerNumero(String s) {
  final limpo = s.replaceAll('R\$', '').replaceAll(' ', '').replaceAll(',', '.');
  return double.tryParse(limpo);
}

class TelaInicialControle extends StatefulWidget {
  const TelaInicialControle({super.key});

  @override
  State<TelaInicialControle> createState() => _TelaInicialControleState();
}

class _TelaInicialControleState extends State<TelaInicialControle> {
  bool _carregando = true;
  bool _perfilCadastrado = false;
  int _abaAtual = 0;

  DateTime _dataAtual = soData(DateTime.now());
  double _saldoAtual = 0.0;

  List<ItemFixo> _entradasFixas = [];
  List<ItemFixo> _saidasFixas = [];
  List<GastoPontual> _gastosPontuais = [];
  List<CompraParcelada> _parceladas = [];
  List<Cofrinho> _cofrinhos = [];

  @override
  void initState() {
    super.initState();
    _carregarTudo();
  }

  Future<File> _getArquivo() async {
    final dir = await getApplicationDocumentsDirectory();
    return File('${dir.path}/meu_bolso_dados.json');
  }

  Future<void> _carregarTudo() async {
    try {
      final arquivo = await _getArquivo();
      if (await arquivo.exists()) {
        final conteudo = await arquivo.readAsString();
        final map = jsonDecode(conteudo) as Map<String, dynamic>;

        _perfilCadastrado = map['perfilCadastrado'] as bool? ?? false;
        _saldoAtual = (map['saldoAtual'] as num?)?.toDouble() ?? 0.0;

        if (map['entradasFixas'] is List) {
          _entradasFixas = (map['entradasFixas'] as List)
              .map((e) => ItemFixo.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (map['saidasFixas'] is List) {
          _saidasFixas = (map['saidasFixas'] as List)
              .map((e) => ItemFixo.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (map['gastosPontuais'] is List) {
          _gastosPontuais = (map['gastosPontuais'] as List)
              .map((e) => GastoPontual.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (map['parceladas'] is List) {
          _parceladas = (map['parceladas'] as List)
              .map((e) => CompraParcelada.fromJson(e as Map<String, dynamic>))
              .toList();
        }
        if (map['cofrinhos'] is List) {
          _cofrinhos = (map['cofrinhos'] as List)
              .map((e) => Cofrinho.fromJson(e as Map<String, dynamic>))
              .toList();
        }
      }
    } catch (_) {
      // Se nao houver arquivo valido, segue para o cadastro inicial
    }

    if (_perfilCadastrado) {
      _processarMovimentosAteData();
      await _salvarTudo();
    }

    if (mounted) {
      setState(() => _carregando = false);
    }
  }

  Future<void> _salvarTudo() async {
    try {
      final arquivo = await _getArquivo();
      final dados = {
        'perfilCadastrado': _perfilCadastrado,
        'saldoAtual': _saldoAtual,
        'entradasFixas': _entradasFixas.map((e) => e.toJson()).toList(),
        'saidasFixas': _saidasFixas.map((e) => e.toJson()).toList(),
        'gastosPontuais': _gastosPontuais.map((e) => e.toJson()).toList(),
        'parceladas': _parceladas.map((e) => e.toJson()).toList(),
        'cofrinhos': _cofrinhos.map((e) => e.toJson()).toList(),
      };
      await arquivo.writeAsString(jsonEncode(dados));
    } catch (_) {}
  }

  void _processarMovimentosAteData() {
    final hoje = soData(_dataAtual);

    // 1. Entradas fixas do mes cuja data ja chegou
    for (final entrada in _entradasFixas) {
      final dataPrevista = soData(entrada.dataNoMes(hoje));
      if (!entrada.foiAplicadoNoMes(hoje) && !dataPrevista.isAfter(hoje)) {
        _saldoAtual += entrada.valor;
        entrada.marcarAplicadoNoMes(hoje);
      }
    }

    // 2. Saidas fixas recorrentes do mes cuja data ja chegou
    for (final saida in _saidasFixas) {
      final dataPrevista = soData(saida.dataNoMes(hoje));
      if (!saida.foiAplicadoNoMes(hoje) && !dataPrevista.isAfter(hoje)) {
        _saldoAtual -= saida.valor;
        saida.marcarAplicadoNoMes(hoje);
      }
    }

    // 3. Gastos pontuais cuja data ja chegou
    for (final gasto in _gastosPontuais) {
      final dataGasto = soData(gasto.data);
      if (!gasto.aplicadoNoSaldo && !dataGasto.isAfter(hoje)) {
        _saldoAtual -= gasto.valor;
        gasto.aplicadoNoSaldo = true;
      }
    }

    // 4. Parcelas ativas no mes cujo dia de cobranca ja chegou
    for (final compra in _parceladas) {
      if (compra.estaAtivaNoMes(hoje) && !compra.foiDescontadaNoMes(hoje)) {
        final dataParcela = soData(compra.dataCobrancaNoMes(hoje));
        if (!dataParcela.isAfter(hoje)) {
          _saldoAtual -= compra.valorParcela;
          compra.marcarDescontadaNoMes(hoje);
        }
      }
    }
  }

  // Totais planejados e pendentes no mes para calcular o fechamento do mes
  double get _totalEntradasPlanejadasMes =>
      _entradasFixas.fold(0, (soma, e) => soma + e.valor);

  double get _entradasAindaNaoRecebidasMes => _entradasFixas
      .where((e) => !e.foiAplicadoNoMes(_dataAtual))
      .fold(0, (soma, e) => soma + e.valor);

  double get _totalSaidasFixasMes =>
      _saidasFixas.fold(0, (soma, s) => soma + s.valor);

  double get _saidasFixasPendentesMes => _saidasFixas
      .where((s) => !s.foiAplicadoNoMes(_dataAtual))
      .fold(0, (soma, s) => soma + s.valor);

  List<GastoPontual> get _gastosPontuaisDoMes => _gastosPontuais
      .where((g) => g.data.year == _dataAtual.year && g.data.month == _dataAtual.month)
      .toList();

  double get _totalGastosPontuaisMes =>
      _gastosPontuaisDoMes.fold(0, (soma, g) => soma + g.valor);

  double get _gastosPontuaisPendentesMes => _gastosPontuaisDoMes
      .where((g) => !g.aplicadoNoSaldo)
      .fold(0, (soma, g) => soma + g.valor);

  List<CompraParcelada> get _parcelasAtivasDoMes =>
      _parceladas.where((p) => p.estaAtivaNoMes(_dataAtual)).toList();

  double get _totalParcelasDoMes =>
      _parcelasAtivasDoMes.fold(0, (soma, p) => soma + p.valorParcela);

  double get _parcelasPendentesDoMes => _parcelasAtivasDoMes
      .where((p) => !p.foiDescontadaNoMes(_dataAtual))
      .fold(0, (soma, p) => soma + p.valorParcela);

  // Quanto vai sobrar (ou faltar, se negativo) no fim do mes
  double get _previsaoFimDoMes =>
      _saldoAtual +
      _entradasAindaNaoRecebidasMes -
      _saidasFixasPendentesMes -
      _gastosPontuaisPendentesMes -
      _parcelasPendentesDoMes;

  double get _totalNosCofrinhos =>
      _cofrinhos.fold(0, (soma, c) => soma + c.valorGuardado);

  @override
  Widget build(BuildContext context) {
    if (_carregando) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    if (!_perfilCadastrado) {
      return _TelaCadastroInicial(
        onConcluir: (saldoInicial, entradas, saidas) async {
          setState(() {
            _saldoAtual = saldoInicial;
            _entradasFixas = entradas;
            _saidasFixas = saidas;
            _perfilCadastrado = true;
            _processarMovimentosAteData();
          });
          await _salvarTudo();
        },
      );
    }

    final telas = [
      _buildAbaResumoECofrinhos(),
      _buildAbaGastosEParcelas(),
      _buildAbaFixosEBalanco(),
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text('Meu Bolso • ${fmtData(_dataAtual)}'),
        actions: [
          IconButton(
            tooltip: 'Avançar / mudar data para testar o mês',
            icon: const Icon(Icons.calendar_month),
            onPressed: () async {
              final nova = await showDatePicker(
                context: context,
                initialDate: _dataAtual,
                firstDate: DateTime(2020),
                lastDate: DateTime(2035),
              );
              if (nova != null) {
                setState(() {
                  _dataAtual = soData(nova);
                  _processarMovimentosAteData();
                });
                await _salvarTudo();
              }
            },
          ),
          IconButton(
            tooltip: 'Refazer cadastro inicial',
            icon: const Icon(Icons.restart_alt),
            onPressed: _confirmarResetarPerfil,
          ),
        ],
      ),
      body: telas[_abaAtual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _abaAtual,
        onDestinationSelected: (i) => setState(() => _abaAtual = i),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.account_balance_wallet), label: 'Bolso & Cofrinhos'),
          NavigationDestination(icon: Icon(Icons.shopping_bag), label: 'Gastos & Parcelas'),
          NavigationDestination(icon: Icon(Icons.analytics), label: 'Fixos & Balanço'),
        ],
      ),
    );
  }

  Future<void> _confirmarResetarPerfil() async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Refazer perfil inicial?'),
        content: const Text('Isso apaga os dados atuais para você testar o primeiro acesso novamente.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                _perfilCadastrado = false;
                _saldoAtual = 0;
                _entradasFixas = [];
                _saidasFixas = [];
                _gastosPontuais = [];
                _parceladas = [];
                _cofrinhos = [];
              });
              final arq = await _getArquivo();
              if (await arq.exists()) {
                await arq.delete();
              }
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Refazer'),
          ),
        ],
      ),
    );
  }

  //ABA 1 BOLSO E COFRINHOS

  Widget _buildAbaResumoECofrinhos() {
    final previsao = _previsaoFimDoMes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Saldo atual no bolso'),
                Text(
                  fmtMoeda(_saldoAtual),
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.bold,
                    color: _saldoAtual >= 0 ? Colors.green.shade800 : Colors.red.shade700,
                  ),
                ),
                const SizedBox(height: 6),
                Text('Total reservado em cofrinhos: ${fmtMoeda(_totalNosCofrinhos)}'),
                const Divider(height: 20),
                Text(
                  previsao >= 0
                      ? 'Previsão de sobra no fim de ${fmtMesAno(_dataAtual)}: ${fmtMoeda(previsao)}'
                      : 'Previsão negativa no fim de ${fmtMesAno(_dataAtual)}: ${fmtMoeda(previsao)}',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: previsao >= 0 ? Colors.green.shade800 : Colors.red.shade700,
                  ),
                ),
                const SizedBox(height: 12),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    OutlinedButton(
                      onPressed: _editarSaldoAtual,
                      child: const Text('Ajustar saldo'),
                    ),
                    ElevatedButton(
                      onPressed: _abrirCriarCofrinho,
                      child: const Text('+ Criar cofrinho'),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('Meus Cofrinhos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_cofrinhos.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nenhum cofrinho criado ainda. Crie um com o nome do seu objetivo.'),
            ),
          )
        else
          ..._cofrinhos.map(
            (cofre) => Card(
              child: ListTile(
                title: Text(cofre.nomeObjetivo),
                subtitle: Text('Guardado: ${fmtMoeda(cofre.valorGuardado)}'),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ElevatedButton(
                      onPressed: () => _abrirMovimentarCofrinho(cofre, guardar: true),
                      child: const Text('Guardar'),
                    ),
                    const SizedBox(width: 4),
                    TextButton(
                      onPressed: () => _abrirMovimentarCofrinho(cofre, guardar: false),
                      child: const Text('Resgatar'),
                    ),
                    IconButton(
                      tooltip: 'Excluir cofrinho',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => _excluirCofrinho(cofre),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _editarSaldoAtual() async {
    final ctrl = TextEditingController(text: _saldoAtual.toStringAsFixed(2).replaceAll('.', ','));
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Ajustar saldo atual'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Valor no bolso (R\$)'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final v = lerNumero(ctrl.text);
              if (v != null) {
                setState(() => _saldoAtual = v);
                await _salvarTudo();
                if (ctx.mounted) Navigator.pop(ctx);
              }
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }

  Future<void> _abrirCriarCofrinho() async {
    final objetivoCtrl = TextEditingController();
    final valorInicialCtrl = TextEditingController();
    bool guardarAgora = false;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Novo Cofrinho'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: objetivoCtrl,
                decoration: const InputDecoration(labelText: 'Nome do objetivo (ex.: Viagem, PC)'),
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Inserir valor inicial agora'),
                subtitle: const Text('Se desligado, cria zerado para guardar depois'),
                value: guardarAgora,
                onChanged: (v) => setLocal(() => guardarAgora = v),
              ),
              if (guardarAgora)
                TextField(
                  controller: valorInicialCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: InputDecoration(
                    labelText: 'Valor para guardar agora (R\$)',
                    helperText: 'Saldo atual: ${fmtMoeda(_saldoAtual)}',
                  ),
                ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final nome = objetivoCtrl.text.trim();
                if (nome.isEmpty) return;

                double valor = 0;
                if (guardarAgora) {
                  valor = lerNumero(valorInicialCtrl.text) ?? 0;
                  if (valor <= 0) return;
                  if (valor > _saldoAtual) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Saldo atual insuficiente para guardar esse valor.')),
                    );
                    return;
                  }
                }

                setState(() {
                  _saldoAtual -= valor;
                  _cofrinhos.add(
                    Cofrinho(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      nomeObjetivo: nome,
                      valorGuardado: valor,
                    ),
                  );
                });
                await _salvarTudo();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Criar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirMovimentarCofrinho(Cofrinho cofre, {required bool guardar}) async {
    final ctrl = TextEditingController();
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(guardar ? 'Guardar em "${cofre.nomeObjetivo}"' : 'Resgatar de "${cofre.nomeObjetivo}"'),
        content: TextField(
          controller: ctrl,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            labelText: 'Valor (R\$)',
            helperText: guardar
                ? 'Disponível no saldo atual: ${fmtMoeda(_saldoAtual)}'
                : 'Guardado no cofrinho: ${fmtMoeda(cofre.valorGuardado)}',
          ),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final v = lerNumero(ctrl.text);
              if (v == null || v <= 0) return;

              if (guardar && v > _saldoAtual) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Saldo atual insuficiente.')),
                );
                return;
              }
              if (!guardar && v > cofre.valorGuardado) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Valor maior do que o guardado neste cofrinho.')),
                );
                return;
              }

              setState(() {
                if (guardar) {
                  _saldoAtual -= v;
                  cofre.valorGuardado += v;
                } else {
                  cofre.valorGuardado -= v;
                  _saldoAtual += v;
                }
              });
              await _salvarTudo();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: Text(guardar ? 'Guardar' : 'Resgatar'),
          ),
        ],
      ),
    );
  }

  Future<void> _excluirCofrinho(Cofrinho cofre) async {
    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Excluir "${cofre.nomeObjetivo}"?'),
        content: Text(
          cofre.valorGuardado > 0
              ? 'O valor de ${fmtMoeda(cofre.valorGuardado)} voltará para o saldo atual no bolso.'
              : 'Este cofrinho será removido.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              setState(() {
                if (cofre.valorGuardado > 0) {
                  _saldoAtual += cofre.valorGuardado;
                }
                _cofrinhos.removeWhere((c) => c.id == cofre.id);
              });
              await _salvarTudo();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
  }

  //ABA 2 GASTOS PONTUAIS E PARCELADAS

  Widget _buildAbaGastosEParcelas() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _abrirNovoGastoPontual,
                icon: const Icon(Icons.add),
                label: const Text('Gasto pontual'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _abrirNovaCompraParcelada,
                icon: const Icon(Icons.credit_card),
                label: const Text('Compra parcelada'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text('Compras Parceladas', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        if (_parceladas.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nenhuma compra parcelada cadastrada.'),
            ),
          )
        else
          ..._parceladas.map((compra) {
            final ativa = compra.estaAtivaNoMes(_dataAtual);
            final descontada = compra.foiDescontadaNoMes(_dataAtual);
            final numParcela = ativa ? compra.parcelaAtualNoMes(_dataAtual) : 0;

            return Card(
              child: ListTile(
                title: Text(compra.titulo),
                subtitle: Text(
                  '${compra.totalParcelas}x de ${fmtMoeda(compra.valorParcela)} (Total: ${fmtMoeda(compra.valorTotal)})\n'
                  'Início: ${fmtMesAno(compra.mesInicio)} • Acaba em: ${fmtMesAno(compra.mesTermino)} • Dia ${compra.diaCobranca}\n'
                  '${ativa ? "Parcela $numParcela/${compra.totalParcelas} (${descontada ? "Já descontada este mês" : "Vai descontar no dia ${compra.diaCobranca}"})" : "Fora do mês atual"}',
                ),
                isThreeLine: true,
                trailing: IconButton(
                  tooltip: 'Excluir compra parcelada',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () async {
                    setState(() => _parceladas.removeWhere((p) => p.id == compra.id));
                    await _salvarTudo();
                  },
                ),
              ),
            );
          }),
        const SizedBox(height: 16),
        Text(
          'Gastos Pontuais em ${fmtMesAno(_dataAtual)}',
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        if (_gastosPontuaisDoMes.isEmpty)
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Text('Nenhum gasto pontual registrado neste mês.'),
            ),
          )
        else
          ..._gastosPontuaisDoMes.map(
            (gasto) => Card(
              child: ListTile(
                title: Text(gasto.descricao),
                subtitle: Text(
                  'Data: ${fmtData(gasto.data)} • ${gasto.aplicadoNoSaldo ? "Já subtraído do saldo" : "Agendado para subtrair na data"}',
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      '- ${fmtMoeda(gasto.valor)}',
                      style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                    ),
                    IconButton(
                      tooltip: 'Excluir gasto pontual',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () async {
                        setState(() => _gastosPontuais.removeWhere((g) => g.id == gasto.id));
                        await _salvarTudo();
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Future<void> _abrirNovoGastoPontual() async {
    final descCtrl = TextEditingController();
    final valorCtrl = TextEditingController();
    DateTime dataEscolhida = _dataAtual;

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Novo Gasto Pontual'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: descCtrl,
                decoration: const InputDecoration(labelText: 'Descrição do gasto'),
              ),
              TextField(
                controller: valorCtrl,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                decoration: const InputDecoration(labelText: 'Valor (R\$)'),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Data: ${fmtData(dataEscolhida)}'),
                  TextButton(
                    onPressed: () async {
                      final d = await showDatePicker(
                        context: ctx,
                        initialDate: dataEscolhida,
                        firstDate: DateTime(2020),
                        lastDate: DateTime(2035),
                      );
                      if (d != null) setLocal(() => dataEscolhida = soData(d));
                    },
                    child: const Text('Escolher data'),
                  ),
                ],
              ),
            ],
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final desc = descCtrl.text.trim();
                final valor = lerNumero(valorCtrl.text);
                if (desc.isEmpty || valor == null || valor <= 0) return;

                setState(() {
                  _gastosPontuais.add(
                    GastoPontual(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      descricao: desc,
                      valor: valor,
                      data: soData(dataEscolhida),
                      aplicadoNoSaldo: false,
                    ),
                  );
                  _processarMovimentosAteData();
                });
                await _salvarTudo();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Adicionar'),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _abrirNovaCompraParcelada() async {
    final tituloCtrl = TextEditingController();
    final totalCtrl = TextEditingController();
    final parcelasCtrl = TextEditingController(text: '3');
    final diaCtrl = TextEditingController(text: '${_dataAtual.day}');
    DateTime mesInicio = DateTime(_dataAtual.year, _dataAtual.month, 1);

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setLocal) => AlertDialog(
          title: const Text('Nova Compra Parcelada'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: tituloCtrl,
                  decoration: const InputDecoration(labelText: 'O que comprou?'),
                ),
                TextField(
                  controller: totalCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(labelText: 'Valor total (R\$)'),
                ),
                TextField(
                  controller: parcelasCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Em quantas vezes?'),
                ),
                TextField(
                  controller: diaCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Dia do mês para descontar (1 a 31)'),
                ),
                const SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('1ª parcela em: ${fmtMesAno(mesInicio)}'),
                    TextButton(
                      onPressed: () async {
                        final d = await showDatePicker(
                          context: ctx,
                          initialDate: mesInicio,
                          firstDate: DateTime(2020),
                          lastDate: DateTime(2035),
                        );
                        if (d != null) {
                          setLocal(() => mesInicio = DateTime(d.year, d.month, 1));
                        }
                      },
                      child: const Text('Mês início'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
            ElevatedButton(
              onPressed: () async {
                final titulo = tituloCtrl.text.trim();
                final total = lerNumero(totalCtrl.text);
                final vezes = int.tryParse(parcelasCtrl.text.trim()) ?? 0;
                final dia = (int.tryParse(diaCtrl.text.trim()) ?? 10).clamp(1, 31);

                if (titulo.isEmpty || total == null || total <= 0 || vezes < 1) return;

                setState(() {
                  _parceladas.add(
                    CompraParcelada(
                      id: DateTime.now().microsecondsSinceEpoch.toString(),
                      titulo: titulo,
                      valorTotal: total,
                      totalParcelas: vezes,
                      mesInicio: mesInicio,
                      diaCobranca: dia,
                    ),
                  );
                  _processarMovimentosAteData();
                });
                await _salvarTudo();
                if (ctx.mounted) Navigator.pop(ctx);
              },
              child: const Text('Salvar'),
            ),
          ],
        ),
      ),
    );
  }

  //ABA 3 BALANÇO DO FIM DO MÊS

  Widget _buildAbaFixosEBalanco() {
    final fimDoMes = _previsaoFimDoMes;

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Balanço de ${fmtMesAno(_dataAtual)}',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text('Saldo atual no bolso hoje: ${fmtMoeda(_saldoAtual)}'),
                const Divider(),
                Text('Entradas fixas do mês: ${fmtMoeda(_totalEntradasPlanejadasMes)} (Falta entrar: ${fmtMoeda(_entradasAindaNaoRecebidasMes)})'),
                Text('Saídas fixas do mês: ${fmtMoeda(_totalSaidasFixasMes)} (Falta sair: ${fmtMoeda(_saidasFixasPendentesMes)})'),
                Text('Parcelas do mês: ${fmtMoeda(_totalParcelasDoMes)} (Falta sair: ${fmtMoeda(_parcelasPendentesDoMes)})'),
                Text('Gastos pontuais do mês: ${fmtMoeda(_totalGastosPontuaisMes)} (Falta sair: ${fmtMoeda(_gastosPontuaisPendentesMes)})'),
                const Divider(),
                Text(
                  fimDoMes >= 0
                      ? 'Vai sobrar no fim do mês: ${fmtMoeda(fimDoMes)}'
                      : 'Vai ficar negativo no fim do mês: ${fmtMoeda(fimDoMes)}',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: fimDoMes >= 0 ? Colors.green.shade800 : Colors.red.shade700,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Salário e Rendas Extras', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => _abrirNovoItemFixo(isEntrada: true),
              child: const Text('+ Adicionar entrada'),
            ),
          ],
        ),
        ..._entradasFixas.map(
          (item) => Card(
            child: ListTile(
              title: Text(item.descricao),
              subtitle: Text(
                'Todo dia ${item.diaDoMes} • ${item.foiAplicadoNoMes(_dataAtual) ? "Já entrou no saldo este mês" : "Vai entrar no dia ${item.diaDoMes}"}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('+ ${fmtMoeda(item.valor)}', style: const TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                  IconButton(
                    tooltip: 'Excluir entrada recorrente',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      setState(() => _entradasFixas.removeWhere((e) => e.id == item.id));
                      await _salvarTudo();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text('Saídas Recorrentes ', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => _abrirNovoItemFixo(isEntrada: false),
              child: const Text('+ Adicionar saída'),
            ),
          ],
        ),
        ..._saidasFixas.map(
          (item) => Card(
            child: ListTile(
              title: Text(item.descricao),
              subtitle: Text(
                'Todo dia ${item.diaDoMes} • ${item.foiAplicadoNoMes(_dataAtual) ? "Já descontada este mês" : "Vai descontar no dia ${item.diaDoMes}"}',
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('- ${fmtMoeda(item.valor)}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                  IconButton(
                    tooltip: 'Excluir saída recorrente',
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () async {
                      setState(() => _saidasFixas.removeWhere((s) => s.id == item.id));
                      await _salvarTudo();
                    },
                  ),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }

  Future<void> _abrirNovoItemFixo({required bool isEntrada}) async {
    final descCtrl = TextEditingController();
    final valorCtrl = TextEditingController();
    final diaCtrl = TextEditingController(text: '5');

    await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEntrada ? 'Nova Entrada Fixa / Extra' : 'Nova Saída Fixa Mensal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: InputDecoration(
                labelText: isEntrada ? 'Descrição (ex.: Salário, Freela)' : 'Descrição (ex.: Aluguel, Internet)',
              ),
            ),
            TextField(
              controller: valorCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Valor mensal (R\$)'),
            ),
            TextField(
              controller: diaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Dia do mês (1 a 31)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              final desc = descCtrl.text.trim();
              final valor = lerNumero(valorCtrl.text);
              final dia = (int.tryParse(diaCtrl.text.trim()) ?? 5).clamp(1, 31);
              if (desc.isEmpty || valor == null || valor <= 0) return;

              final novo = ItemFixo(
                id: DateTime.now().microsecondsSinceEpoch.toString(),
                descricao: desc,
                valor: valor,
                diaDoMes: dia,
                isEntrada: isEntrada,
              );

              setState(() {
                if (isEntrada) {
                  _entradasFixas.add(novo);
                } else {
                  _saidasFixas.add(novo);
                }
                _processarMovimentosAteData();
              });
              await _salvarTudo();
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Salvar'),
          ),
        ],
      ),
    );
  }
}

//TELA DE CADASTRO INICIAL 

class _TelaCadastroInicial extends StatefulWidget {
  final Future<void> Function(
    double saldoInicial,
    List<ItemFixo> entradas,
    List<ItemFixo> saidas,
  ) onConcluir;

  const _TelaCadastroInicial({required this.onConcluir});

  @override
  State<_TelaCadastroInicial> createState() => _TelaCadastroInicialState();
}

class _TelaCadastroInicialState extends State<_TelaCadastroInicial> {
  final _saldoCtrl = TextEditingController();
  final _salarioCtrl = TextEditingController();
  final _diaSalarioCtrl = TextEditingController(text: '5');

  final List<ItemFixo> _entradas = [];
  final List<ItemFixo> _saidas = [];

  void _adicionarItemLista({required bool isEntrada}) {
    final descCtrl = TextEditingController();
    final valorCtrl = TextEditingController();
    final diaCtrl = TextEditingController(text: '10');

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(isEntrada ? 'Adicionar Renda Extra / Entrada' : 'Adicionar Saída Fixa Mensal'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: InputDecoration(
                labelText: isEntrada ? 'Descrição (ex.: Freela, Bico)' : 'Descrição (ex.: Luz, Internet, Academia)',
              ),
            ),
            TextField(
              controller: valorCtrl,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Valor (R\$)'),
            ),
            TextField(
              controller: diaCtrl,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Dia do mês (1 a 31)'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () {
              final desc = descCtrl.text.trim();
              final val = lerNumero(valorCtrl.text);
              final dia = (int.tryParse(diaCtrl.text.trim()) ?? 10).clamp(1, 31);
              if (desc.isEmpty || val == null || val <= 0) return;

              setState(() {
                final item = ItemFixo(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  descricao: desc,
                  valor: val,
                  diaDoMes: dia,
                  isEntrada: isEntrada,
                );
                if (isEntrada) {
                  _entradas.add(item);
                } else {
                  _saidas.add(item);
                }
              });
              Navigator.pop(ctx);
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }

  Future<void> _finalizarCadastro() async {
    final saldo = lerNumero(_saldoCtrl.text);
    if (saldo == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Informe quanto você tem no bolso agora (pode ser 0).')),
      );
      return;
    }

    final todasEntradas = <ItemFixo>[];
    final salario = lerNumero(_salarioCtrl.text);
    final diaSal = (int.tryParse(_diaSalarioCtrl.text.trim()) ?? 5).clamp(1, 31);
    if (salario != null && salario > 0) {
      todasEntradas.add(
        ItemFixo(
          id: 'salario_principal',
          descricao: 'Salário',
          valor: salario,
          diaDoMes: diaSal,
          isEntrada: true,
        ),
      );
    }
    todasEntradas.addAll(_entradas);

    await widget.onConcluir(saldo, todasEntradas, _saidas);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuração Inicial')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            '1. Quanto você tem no bolso agora?',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          TextField(
            controller: _saldoCtrl,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: const InputDecoration(
              labelText: 'Saldo atual (R\$)',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '2. Salário e outras entradas do mês',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                flex: 2,
                child: TextField(
                  controller: _salarioCtrl,
                  keyboardType: const TextInputType.numberWithOptions(decimal: true),
                  decoration: const InputDecoration(
                    labelText: 'Salário (R\$)',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _diaSalarioCtrl,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                    labelText: 'Dia',
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () => _adicionarItemLista(isEntrada: true),
              child: const Text('+ Adicionar renda extra'),
            ),
          ),
          ..._entradas.map(
            (e) => ListTile(
              dense: true,
              title: Text('${e.descricao} (dia ${e.diaDoMes})'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(fmtMoeda(e.valor)),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => setState(() => _entradas.removeWhere((item) => item.id == e.id)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const Text(
            '3. Saídas fixas de todo mês',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 6),
          Align(
            alignment: Alignment.centerLeft,
            child: OutlinedButton(
              onPressed: () => _adicionarItemLista(isEntrada: false),
              child: const Text('+ Adicionar saída recorrente'),
            ),
          ),
          ..._saidas.map(
            (s) => ListTile(
              dense: true,
              title: Text('${s.descricao} (dia ${s.diaDoMes})'),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(fmtMoeda(s.valor)),
                  IconButton(
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: () => setState(() => _saidas.removeWhere((item) => item.id == s.id)),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 24),
          ElevatedButton(
            onPressed: _finalizarCadastro,
            child: const Padding(
              padding: EdgeInsets.symmetric(vertical: 14),
              child: Text('Concluir perfil e abrir app'),
            ),
          ),
        ],
      ),
    );
  }
}