import 'package:flutter/material.dart';
import 'package:printing/printing.dart';

import 'core/app_formatters.dart';
import 'models/contrato_model.dart';
import 'models/orcamento_model.dart';
import 'services/contrato_pdf.dart';
import 'widgets/widgets.dart';

class ContratoForm extends StatefulWidget {
  const ContratoForm({
    super.key,
    required this.resultado,
    this.nomeCliente = '',
    this.dataEvento = '',
  });

  final OrcamentoResultado resultado;
  final String nomeCliente;
  final String dataEvento;

  @override
  State<ContratoForm> createState() => _ContratoFormState();
}

class _ContratoFormState extends State<ContratoForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.nomeCliente);
  final _documento = TextEditingController();
  final _enderecoCliente = TextEditingController();
  final _enderecoEvento = TextEditingController();
  DateTime? _data;
  TimeOfDay? _horario;
  DateTime _dataContrato = DateTime.now();
  bool _gerando = false;

  @override
  void initState() {
    super.initState();
    final partes = widget.dataEvento.split('/').map(int.tryParse).toList();
    if (partes.length == 3 &&
        partes.every((parte) => parte != null) &&
        partes[2]! >= 2000 &&
        partes[2]! <= 2100 &&
        partes[1]! >= 1 &&
        partes[1]! <= 12 &&
        partes[0]! >= 1 &&
        partes[0]! <= 31) {
      final data = DateTime(partes[2]!, partes[1]!, partes[0]!);
      if (data.year == partes[2] &&
          data.month == partes[1] &&
          data.day == partes[0] &&
          data.year >= 2000 &&
          data.year <= 2100) {
        _data = data;
      }
    }
  }

  @override
  void dispose() {
    _nome.dispose();
    _documento.dispose();
    _enderecoCliente.dispose();
    _enderecoEvento.dispose();
    super.dispose();
  }

  Future<void> _escolherData({bool assinatura = false}) async {
    final data = await showDatePicker(
      context: context,
      initialDate: assinatura ? _dataContrato : _data ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100, 12, 31),
    );
    if (data == null || !mounted) return;
    setState(() {
      if (assinatura) {
        _dataContrato = data;
      } else {
        _data = data;
      }
    });
  }

  Future<void> _escolherHorario() async {
    final horario = await showTimePicker(
      context: context,
      initialTime: _horario ?? const TimeOfDay(hour: 19, minute: 0),
    );
    if (horario != null && mounted) setState(() => _horario = horario);
  }

  Future<void> _gerar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _gerando = true);
    final contrato = Contrato(
      orcamento: widget.resultado,
      nomeCliente: _nome.text.trim(),
      documentoCliente: _documento.text.trim(),
      enderecoCliente: _enderecoCliente.text.trim(),
      enderecoEvento: _enderecoEvento.text.trim(),
      inicio: DateTime(_data!.year, _data!.month, _data!.day, _horario!.hour,
          _horario!.minute),
      dataContrato: _dataContrato,
    );
    try {
      final bytes = await criarContratoPdf(contrato);
      if (!mounted) return;
      await Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: const Text('Contrato Homes Pizzaria')),
          body: PdfPreview(
            build: (_) async => bytes,
            pdfFileName: 'contrato-homes-pizzaria.pdf',
            canChangePageFormat: false,
            canChangeOrientation: false,
            canDebug: false,
          ),
        ),
      ));
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível gerar o contrato.')),
      );
    } finally {
      if (mounted) setState(() => _gerando = false);
    }
  }

  Widget _campo(TextEditingController controller, String label,
          {int maxLength = 120, int maxLines = 1}) =>
      Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: TextFormField(
          controller: controller,
          decoration: InputDecoration(labelText: label),
          maxLength: maxLength,
          maxLines: maxLines,
          textCapitalization: TextCapitalization.words,
          validator: (value) => value == null || value.trim().length < 3
              ? 'Preencha $label'
              : null,
        ),
      );

  @override
  Widget build(BuildContext context) {
    final r = widget.resultado;
    return Scaffold(
      appBar: AppBar(title: const Text('Dados para o contrato')),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 720),
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Confira o orçamento',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        Text(
                            '${r.convidados} convidados • ${r.duracaoHoras} horas\n'
                            '${r.quantidadeGarcons} garçom(ns) de pizza • '
                            '${r.quantidadeGarconsBebida} de bebida\n'
                            'Deslocamento: ${formatCurrency(r.regiao.deslocamento)}\n'
                            'Total: ${formatCurrency(r.total)}'),
                        const SizedBox(height: 8),
                        const Text(
                            'Pagamento ao final do evento em Pix ou dinheiro. '
                            'A equipe inclui 1 pizzaiolo, conforme o modelo. '
                            'Para alterar o orçamento, volte à tela anterior.'),
                        const SizedBox(height: 22),
                        Text('Dados do cliente',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 14),
                        _campo(_nome, 'Nome completo do cliente'),
                        _campo(_documento, 'RG ou CPF', maxLength: 30),
                        _campo(_enderecoCliente, 'Endereço do cliente',
                            maxLength: 300, maxLines: 2),
                        Text('Dados do evento',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 14),
                        _campo(_enderecoEvento, 'Endereço do evento',
                            maxLength: 300, maxLines: 2),
                        FormField<DateTime>(
                          key: ValueKey(_data),
                          initialValue: _data,
                          validator: (value) => value == null
                              ? 'Selecione a data do evento'
                              : null,
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppPickerField(
                                label: 'Data do evento',
                                value: _data == null
                                    ? 'Selecionar data'
                                    : formatDate(_data!),
                                icon: Icons.calendar_today_outlined,
                                onTap: _escolherData,
                              ),
                              if (field.hasError)
                                Text(field.errorText!,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        FormField<TimeOfDay>(
                          key: ValueKey(_horario),
                          initialValue: _horario,
                          validator: (value) => value == null
                              ? 'Selecione o horário de início'
                              : null,
                          builder: (field) => Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              AppPickerField(
                                label: 'Início do rodízio',
                                value: _horario == null
                                    ? 'Selecionar horário'
                                    : '${_horario!.hour.toString().padLeft(2, '0')}:'
                                        '${_horario!.minute.toString().padLeft(2, '0')}',
                                icon: Icons.schedule_outlined,
                                onTap: _escolherHorario,
                              ),
                              if (field.hasError)
                                Text(field.errorText!,
                                    style: TextStyle(
                                        color: Theme.of(context)
                                            .colorScheme
                                            .error)),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text('Chegada da equipe: 1 hora antes. '
                            'O término será calculado pela duração do orçamento.'),
                        const SizedBox(height: 22),
                        AppPickerField(
                          label: 'Data de assinatura do contrato',
                          value: formatDate(_dataContrato),
                          icon: Icons.edit_calendar_outlined,
                          onTap: () => _escolherData(assinatura: true),
                        ),
                        const SizedBox(height: 22),
                        Text('Dados fixos da contratada',
                            style: Theme.of(context).textTheme.titleLarge),
                        const SizedBox(height: 8),
                        const Text(Contrato.identificacaoContratada),
                        const SizedBox(height: 22),
                        AppSubmitButton(
                          label: 'Gerar contrato em PDF',
                          loadingLabel: 'Gerando contrato...',
                          isLoading: _gerando,
                          onPressed: _gerar,
                          icon: Icons.picture_as_pdf_outlined,
                        ),
                        const SizedBox(height: 8),
                        const Text(
                            'Confira o contrato na prévia antes de imprimir '
                            'ou compartilhar o PDF.'),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
