import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';

import 'app_theme.dart';
import 'contrato_form.dart';
import 'controllers/orcamento_controller.dart';
import 'models/orcamento_model.dart';
import 'widgets/widgets.dart';

List<({String titulo, String texto})> _comoFunciona(int horas) => [
      (
        titulo: 'Preparação e duração',
        texto:
            'Nossa equipe chega de 1h a 1h30 antes do horário agendado para organizar toda a estrutura. O evento tem duração de $horas horas de serviço.',
      ),
      (
        titulo: 'Estrutura completa',
        texto:
            'Levamos todos os utensílios necessários, incluindo forno, gás e guardanapos especiais para servir as pizzas.',
      ),
      (
        titulo: 'O que precisamos no local',
        texto:
            'Apenas um espaço organizado com uma mesa para a montagem e o corte das pizzas, além de um espaço seguro para o nosso forno.',
      ),
      (
        titulo: 'Cardápio',
        texto:
            'São servidas pizzas salgadas e doces à vontade durante as $horas horas. Normalmente, reservamos a última hora para as pizzas doces.',
      ),
      (
        titulo: 'Condições para crianças',
        texto:
            'Menores de 6 anos são isentos. Crianças de 7 a 10 anos pagam apenas meia-entrada.',
      ),
    ];

class Orcamento extends StatefulWidget {
  const Orcamento({super.key});
  @override
  State<Orcamento> createState() => _OrcamentoState();
}

class _OrcamentoState extends State<Orcamento> {
  final _formKey = GlobalKey<FormState>();
  final _convidados = TextEditingController(text: '50');
  final _cliente = TextEditingController();
  final _dataEvento = TextEditingController();
  bool _incluirGarcomBebida = false;
  RegiaoEvento _regiao = RegiaoEvento.proximidades;
  OrcamentoResultado? _resultado;

  @override
  void dispose() {
    _convidados.dispose();
    _cliente.dispose();
    _dataEvento.dispose();
    super.dispose();
  }

  String _moeda(num valor) {
    final partes = valor.toStringAsFixed(2).split('.');
    final chars = partes.first.split('').reversed.toList();
    final grupos = <String>[];
    for (var i = 0; i < chars.length; i += 3) {
      grupos.add(chars.skip(i).take(3).toList().reversed.join());
    }
    return 'R\$ ${grupos.reversed.join('.')},${partes.last}';
  }

  void _calcular() {
    if (!_formKey.currentState!.validate()) return;
    final convidados = int.parse(_convidados.text);
    setState(() => _resultado = OrcamentoController.calcular(
        convidados, _regiao,
        incluirGarcomBebida: _incluirGarcomBebida));
    FocusScope.of(context).unfocus();
  }

  Future<Uint8List> _criarPdf(PdfPageFormat format) async {
    final resultado = _resultado!;
    final logoBytes = await rootBundle.load('assets/images/logo_colorida.png');
    final logo = pw.MemoryImage(logoBytes.buffer.asUint8List());
    final cardapioBytes = await Future.wait([
      rootBundle.load('assets/images/cardapio_1.png'),
      rootBundle.load('assets/images/cardapio_2.png'),
      rootBundle.load('assets/images/cardapio_3.png'),
    ]);
    final cardapio = cardapioBytes
        .map((pagina) => pw.MemoryImage(pagina.buffer.asUint8List()))
        .toList();
    final pdf = pw.Document(
        title: "Orçamento - Home's Pizzaria", author: "Home's Pizzaria");
    final red = PdfColor.fromHex('#C6281C');
    final green = PdfColor.fromHex('#176A3B');
    final ink = PdfColor.fromHex('#241A17');
    final line = PdfColor.fromHex('#E9DED3');

    pw.Widget row(String label, String value, {bool strong = false}) =>
        pw.Padding(
          padding: const pw.EdgeInsets.symmetric(vertical: 8),
          child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Expanded(
                    child: pw.Text(label,
                        style: pw.TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: strong
                                ? pw.FontWeight.bold
                                : pw.FontWeight.normal))),
                pw.Text(value,
                    style: pw.TextStyle(
                        color: strong ? red : ink,
                        fontSize: strong ? 14 : 11,
                        fontWeight: strong
                            ? pw.FontWeight.bold
                            : pw.FontWeight.normal)),
              ]),
        );

    pdf.addPage(pw.Page(
      pageFormat: format,
      margin: const pw.EdgeInsets.all(36),
      build: (_) =>
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(crossAxisAlignment: pw.CrossAxisAlignment.center, children: [
          pw.Image(logo, width: 104, height: 104, fit: pw.BoxFit.contain),
          pw.SizedBox(width: 20),
          pw.Expanded(
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                pw.Text('ORÇAMENTO',
                    style: pw.TextStyle(
                        color: red,
                        fontSize: 11,
                        fontWeight: pw.FontWeight.bold,
                        letterSpacing: 2)),
                pw.SizedBox(height: 5),
                pw.Text("Home's Pizzaria",
                    style: pw.TextStyle(
                        color: ink,
                        fontSize: 25,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 4),
                pw.Text('Rodízio de pizza no seu evento',
                    style: const pw.TextStyle(
                        color: PdfColors.grey700, fontSize: 11)),
              ])),
        ]),
        pw.SizedBox(height: 26),
        pw.Container(
          padding: const pw.EdgeInsets.all(18),
          decoration: pw.BoxDecoration(
              color: PdfColor.fromHex('#FFF8EC'),
              borderRadius: pw.BorderRadius.circular(10)),
          child: pw.Row(children: [
            pw.Expanded(
                child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                  pw.Text('CLIENTE',
                      style: pw.TextStyle(
                          color: PdfColors.grey700,
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  pw.Text(
                      _cliente.text.trim().isEmpty
                          ? 'Não informado'
                          : _cliente.text.trim(),
                      style: pw.TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold)),
                ])),
            pw.Expanded(
                child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                  pw.Text('DATA DO EVENTO',
                      style: pw.TextStyle(
                          color: PdfColors.grey700,
                          fontSize: 8,
                          fontWeight: pw.FontWeight.bold)),
                  pw.SizedBox(height: 4),
                  pw.Text(
                      _dataEvento.text.trim().isEmpty
                          ? 'A combinar'
                          : _dataEvento.text.trim(),
                      style: pw.TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: pw.FontWeight.bold)),
                ])),
          ]),
        ),
        pw.SizedBox(height: 24),
        pw.Text('Detalhamento',
            style: pw.TextStyle(
                color: ink, fontSize: 18, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 10),
        pw.Container(
          padding: const pw.EdgeInsets.symmetric(horizontal: 18, vertical: 10),
          decoration: pw.BoxDecoration(
              border: pw.Border.all(color: line),
              borderRadius: pw.BorderRadius.circular(10)),
          child: pw.Column(children: [
            row('${resultado.convidados} pessoas x ${_moeda(resultado.valorPorPessoa)}',
                _moeda(resultado.valorPessoas)),
            pw.Divider(color: line),
            row('${resultado.quantidadeGarcons} garçom(ns) de pizza x ${_moeda(OrcamentoController.valorPorGarcom)}',
                _moeda(resultado.valorGarcons)),
            pw.Divider(color: line),
            if (resultado.quantidadeGarconsBebida > 0) ...[
              row('${resultado.quantidadeGarconsBebida} garçom(ns) de bebida x ${_moeda(OrcamentoController.valorPorGarcom)}',
                  _moeda(resultado.valorGarconsBebida)),
              pw.Divider(color: line),
            ],
            row('Deslocamento', _moeda(resultado.regiao.deslocamento)),
            pw.Divider(color: line),
            row('Duração do evento', '${resultado.duracaoHoras} horas'),
            pw.Divider(color: line, thickness: 1.3),
            row('VALOR TOTAL', _moeda(resultado.total), strong: true),
          ]),
        ),
        pw.SizedBox(height: 22),
        pw.Container(
          width: double.infinity,
          padding: const pw.EdgeInsets.all(16),
          decoration: pw.BoxDecoration(
              color: green, borderRadius: pw.BorderRadius.circular(10)),
          child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text('O que está incluído',
                    style: pw.TextStyle(
                        color: PdfColors.white,
                        fontSize: 13,
                        fontWeight: pw.FontWeight.bold)),
                pw.SizedBox(height: 8),
                pw.Text(
                    'Rodízio de ${resultado.duracaoHoras} horas no local, ingredientes, massas, forno, gás, guardanapos e equipe calculada para o evento.',
                    style: const pw.TextStyle(
                        color: PdfColors.white, fontSize: 10, lineSpacing: 3)),
              ]),
        ),
        pw.Spacer(),
        pw.Divider(color: line),
        pw.SizedBox(height: 8),
        pw.Text(
            'Orçamento sujeito à confirmação de disponibilidade e dos dados do evento. Fale conosco para reservar a data.',
            style: const pw.TextStyle(
                color: PdfColors.grey700, fontSize: 8, lineSpacing: 2)),
        pw.SizedBox(height: 7),
        pw.Text('WhatsApp: (31) 9539-6402  |  Instagram: @pizzaria_homes',
            style: pw.TextStyle(
                color: red, fontSize: 9, fontWeight: pw.FontWeight.bold)),
      ]),
    ));

    pdf.addPage(pw.Page(
      pageFormat: format,
      margin: const pw.EdgeInsets.all(36),
      build: (_) =>
          pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Row(children: [
          pw.Image(logo, width: 62, height: 62, fit: pw.BoxFit.contain),
          pw.SizedBox(width: 16),
          pw.Expanded(
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                pw.Text("Home's Pizzaria",
                    style: pw.TextStyle(
                        color: ink,
                        fontSize: 20,
                        fontWeight: pw.FontWeight.bold)),
                pw.Text('Rodízio de pizza no seu evento',
                    style: const pw.TextStyle(
                        color: PdfColors.grey700, fontSize: 10)),
              ])),
        ]),
        pw.SizedBox(height: 24),
        pw.Text('Como funciona o nosso Rodízio em Eventos',
            style: pw.TextStyle(
                color: red, fontSize: 20, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 8),
        pw.Text(
            'Para este orçamento, o serviço terá ${resultado.duracaoHoras} horas de duração.',
            style: pw.TextStyle(
                color: green, fontSize: 11, fontWeight: pw.FontWeight.bold)),
        pw.SizedBox(height: 20),
        ..._comoFunciona(resultado.duracaoHoras).map((item) => pw.Container(
              width: double.infinity,
              margin: const pw.EdgeInsets.only(bottom: 12),
              padding: const pw.EdgeInsets.all(14),
              decoration: pw.BoxDecoration(
                  color: PdfColor.fromHex('#FFF8EC'),
                  border: pw.Border.all(color: line),
                  borderRadius: pw.BorderRadius.circular(8)),
              child: pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(item.titulo,
                        style: pw.TextStyle(
                            color: ink,
                            fontSize: 11,
                            fontWeight: pw.FontWeight.bold)),
                    pw.SizedBox(height: 4),
                    pw.Text(item.texto,
                        style: const pw.TextStyle(
                            color: PdfColors.grey800,
                            fontSize: 10,
                            lineSpacing: 3)),
                  ]),
            )),
        pw.Spacer(),
        pw.Divider(color: line),
        pw.SizedBox(height: 7),
        pw.Text('WhatsApp: (31) 9539-6402  |  Instagram: @pizzaria_homes',
            style: pw.TextStyle(
                color: red, fontSize: 9, fontWeight: pw.FontWeight.bold)),
      ]),
    ));

    for (final pagina in cardapio) {
      pdf.addPage(pw.Page(
        pageFormat: format,
        margin: pw.EdgeInsets.zero,
        build: (_) => pw.Image(
          pagina,
          width: format.width,
          height: format.height,
          fit: pw.BoxFit.contain,
        ),
      ));
    }
    return pdf.save();
  }

  Future<void> _compartilharPdf() async {
    try {
      final bytes = await _criarPdf(PdfPageFormat.a4);
      await Printing.sharePdf(
        bytes: bytes,
        filename: 'orcamento-homes-pizzaria.pdf',
        subject: "Orçamento - Home's Pizzaria",
        body: "Olá! Segue o orçamento da Home's Pizzaria com o cardápio.",
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Não foi possível compartilhar o orçamento.'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
        currentIndex: 2,
        eyebrow: 'Simulação rápida',
        title: 'Monte seu orçamento',
        subtitle:
            'Informe os dados do evento. O número de garçons é calculado automaticamente: um profissional a cada 50 pessoas.',
        maxWidth: 980,
        contentPadding: AppLayout.shortPagePadding,
        child: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          final form = _FormCard(
            formKey: _formKey,
            convidados: _convidados,
            cliente: _cliente,
            dataEvento: _dataEvento,
            regiao: _regiao,
            onRegiao: (value) => setState(() {
              _regiao = value;
              _resultado = null;
            }),
            incluirGarcomBebida: _incluirGarcomBebida,
            onGarcomBebida: (value) => setState(() {
              _incluirGarcomBebida = value;
              _resultado = null;
            }),
            onChanged: () {
              if (_resultado != null) setState(() => _resultado = null);
            },
            onCalcular: _calcular,
          );
          final result = _ResultCard(
            resultado: _resultado,
            moeda: _moeda,
            onShare: _resultado == null ? null : _compartilharPdf,
            onContrato: () =>
                Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => ContratoForm(
                resultado: _resultado!,
                nomeCliente: _cliente.text.trim(),
                dataEvento: _dataEvento.text.trim(),
              ),
            )),
          );
          return wide
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: form),
                  const SizedBox(width: 18),
                  Expanded(child: result)
                ])
              : Column(children: [form, const SizedBox(height: 18), result]);
        }),
      );
}

class _FormCard extends StatelessWidget {
  const _FormCard(
      {required this.formKey,
      required this.convidados,
      required this.cliente,
      required this.dataEvento,
      required this.regiao,
      required this.onRegiao,
      required this.incluirGarcomBebida,
      required this.onGarcomBebida,
      required this.onChanged,
      required this.onCalcular});
  final GlobalKey<FormState> formKey;
  final TextEditingController convidados;
  final TextEditingController cliente;
  final TextEditingController dataEvento;
  final RegiaoEvento regiao;
  final ValueChanged<RegiaoEvento> onRegiao;
  final bool incluirGarcomBebida;
  final ValueChanged<bool> onGarcomBebida;
  final VoidCallback onChanged;
  final VoidCallback onCalcular;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Form(
              key: formKey,
              onChanged: onChanged,
              child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Dados do evento',
                        style: Theme.of(context).textTheme.titleLarge),
                    const SizedBox(height: 18),
                    TextFormField(
                        controller: convidados,
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly
                        ],
                        decoration: const InputDecoration(
                            labelText: 'Número de convidados',
                            prefixIcon: Icon(Icons.groups_outlined)),
                        validator: (value) {
                          final numero = int.tryParse(value ?? '');
                          if (numero == null) {
                            return 'Informe o número de convidados';
                          }
                          if (numero < OrcamentoController.minimoConvidados) {
                            return 'Mínimo de ${OrcamentoController.minimoConvidados} pessoas';
                          }
                          return null;
                        }),
                    const SizedBox(height: 14),
                    DropdownButtonFormField<RegiaoEvento>(
                        isExpanded: true,
                        initialValue: regiao,
                        decoration: const InputDecoration(
                            labelText: 'Região do evento',
                            prefixIcon: Icon(Icons.location_on_outlined)),
                        items: RegiaoEvento.values
                            .map((item) => DropdownMenuItem(
                                value: item, child: Text(item.label)))
                            .toList(),
                        onChanged: (value) {
                          if (value != null) onRegiao(value);
                        }),
                    const SizedBox(height: 14),
                    SwitchListTile.adaptive(
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Incluir garçom de bebida'),
                      subtitle: const Text(
                          'Um profissional a cada 50 convidados, a R\$ 150 cada. Bebidas não incluídas.'),
                      value: incluirGarcomBebida,
                      onChanged: onGarcomBebida,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                        controller: cliente,
                        textCapitalization: TextCapitalization.words,
                        decoration: const InputDecoration(
                            labelText: 'Nome do cliente (opcional)',
                            prefixIcon: Icon(Icons.person_outline))),
                    const SizedBox(height: 14),
                    TextFormField(
                        controller: dataEvento,
                        decoration: const InputDecoration(
                            labelText: 'Data do evento (opcional)',
                            hintText: 'Ex.: 15/12/2026',
                            prefixIcon: Icon(Icons.calendar_today_outlined))),
                    const SizedBox(height: 18),
                    SizedBox(
                        width: double.infinity,
                        child: FilledButton.icon(
                            onPressed: onCalcular,
                            icon: const Icon(Icons.calculate_outlined),
                            label: const Text('Calcular orçamento'))),
                  ])),
        ),
      );
}

class _ResultCard extends StatelessWidget {
  const _ResultCard(
      {required this.resultado,
      required this.moeda,
      required this.onShare,
      required this.onContrato});
  final OrcamentoResultado? resultado;
  final String Function(num) moeda;
  final VoidCallback? onShare;
  final VoidCallback onContrato;

  @override
  Widget build(BuildContext context) {
    if (resultado == null) {
      return Card(
          child: Padding(
              padding: const EdgeInsets.all(30),
              child: Column(children: [
                Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                        color: AppColors.green.withValues(alpha: .1),
                        shape: BoxShape.circle),
                    child: const Icon(Icons.receipt_long_outlined,
                        color: AppColors.green, size: 34)),
                const SizedBox(height: 18),
                Text('Seu resumo aparece aqui',
                    style: Theme.of(context).textTheme.titleLarge),
                const SizedBox(height: 8),
                const Text(
                    'Preencha os dados ao lado para ver o valor detalhado.',
                    textAlign: TextAlign.center),
              ])));
    }
    final r = resultado!;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('ORÇAMENTO ESTIMADO',
              style: TextStyle(
                  color: AppColors.green,
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.2)),
          const SizedBox(height: 7),
          Text(moeda(r.total),
              style: Theme.of(context)
                  .textTheme
                  .displaySmall
                  ?.copyWith(color: AppColors.red)),
          const SizedBox(height: 22),
          _line('${r.convidados} pessoas × ${moeda(r.valorPorPessoa)}',
              moeda(r.valorPessoas)),
          _line(
              '${r.quantidadeGarcons} garçom(ns) de pizza × ${moeda(OrcamentoController.valorPorGarcom)}',
              moeda(r.valorGarcons)),
          if (r.quantidadeGarconsBebida > 0)
            _line(
                '${r.quantidadeGarconsBebida} garçom(ns) de bebida × ${moeda(OrcamentoController.valorPorGarcom)}',
                moeda(r.valorGarconsBebida)),
          _line(
              'Deslocamento • ${r.regiao.label}', moeda(r.regiao.deslocamento)),
          _line('Duração do evento', '${r.duracaoHoras} horas'),
          const Divider(height: 30),
          const Text('Como funciona o nosso rodízio',
              style: TextStyle(fontWeight: FontWeight.w800)),
          const SizedBox(height: 10),
          ..._comoFunciona(r.duracaoHoras).map((item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Text.rich(TextSpan(children: [
                  TextSpan(
                      text: '${item.titulo}: ',
                      style: const TextStyle(fontWeight: FontWeight.w700)),
                  TextSpan(text: item.texto),
                ])),
              )),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: onContrato,
              icon: const Icon(Icons.description_outlined),
              label: const Text('Gerar contrato'),
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                  onPressed: onShare,
                  icon: const Icon(Icons.share_rounded),
                  label: const Text('Compartilhar PDF (WhatsApp)'),
                  style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 54),
                      foregroundColor: AppColors.red,
                      side: const BorderSide(color: AppColors.red),
                      shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16))))),
          const SizedBox(height: 10),
          const Text(
              'O PDF será anexado automaticamente. Escolha o WhatsApp e a conversa para enviar.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: AppColors.muted)),
        ]),
      ),
    );
  }

  Widget _line(String label, String value) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(label)),
        const SizedBox(width: 10),
        Text(value,
            style: const TextStyle(
                color: AppColors.ink, fontWeight: FontWeight.w800))
      ]));
}
