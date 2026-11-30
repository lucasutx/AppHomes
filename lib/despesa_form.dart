import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'controllers/despesas_controller.dart';
import 'core/app_formatters.dart';
import 'models/despesa_model.dart';
import 'widgets/widgets.dart';

class DespesaForm extends StatefulWidget {
  const DespesaForm({
    super.key,
    required this.controller,
    this.despesa,
  });

  final DespesasController controller;
  final Despesa? despesa;

  @override
  State<DespesaForm> createState() => _DespesaFormState();
}

class _DespesaFormState extends State<DespesaForm> {
  final _formKey = GlobalKey<FormState>();
  late final _valor = TextEditingController(
      text: widget.despesa == null
          ? ''
          : widget.despesa!.valor.toStringAsFixed(2).replaceAll('.', ','));
  late final _observacao =
      TextEditingController(text: widget.despesa?.observacao);
  late CategoriaDespesa _categoria =
      widget.despesa?.categoria ?? CategoriaDespesa.eventos;
  late TipoLancamento _tipo = widget.despesa?.tipo ?? TipoLancamento.entrada;
  late DateTime _data = widget.despesa?.data ?? DateTime.now();
  bool _salvando = false;

  @override
  void dispose() {
    _valor.dispose();
    _observacao.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _data,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 5, 12, 31),
    );
    if (data != null) setState(() => _data = data);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await widget.controller.salvar(Despesa(
        id: widget.despesa?.id ?? '',
        descricao: widget.despesa?.descricao ?? _categoria.label,
        valor: _parseValue(_valor.text)!,
        tipo: _tipo,
        categoria: _categoria,
        data: _data,
        observacao: _observacao.text.trim(),
      ));
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o lançamento.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
            22, 16, 22, MediaQuery.viewInsetsOf(context).bottom + 24),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      widget.despesa == null
                          ? 'Novo lançamento'
                          : 'Editar lançamento',
                      style: Theme.of(context).textTheme.headlineMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Fechar',
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.close),
                  ),
                ]),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: SegmentedButton<TipoLancamento>(
                    segments: const [
                      ButtonSegment(
                        value: TipoLancamento.entrada,
                        icon: Icon(Icons.add_circle_outline),
                        label: Text('Entrada'),
                      ),
                      ButtonSegment(
                        value: TipoLancamento.despesa,
                        icon: Icon(Icons.remove_circle_outline),
                        label: Text('Despesa'),
                      ),
                    ],
                    selected: {_tipo},
                    onSelectionChanged: (value) {
                      setState(() {
                        _tipo = value.first;
                        _categoria = _tipo == TipoLancamento.entrada
                            ? CategoriaDespesa.eventos
                            : CategoriaDespesa.ingredientes;
                      });
                    },
                  ),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _valor,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9.,]'))
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Valor',
                    prefixText: 'R\$ ',
                    prefixIcon: Icon(Icons.payments_outlined),
                  ),
                  validator: (value) {
                    final numero = _parseValue(value ?? '');
                    return numero == null || numero <= 0
                        ? 'Informe um valor válido'
                        : null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<CategoriaDespesa>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: CategoriaDespesa.values
                      .where((categoria) => _tipo == TipoLancamento.entrada
                          ? categoria == CategoriaDespesa.eventos
                          : categoria != CategoriaDespesa.eventos)
                      .map((categoria) => DropdownMenuItem(
                            value: categoria,
                            child: Text(categoria.label),
                          ))
                      .toList(),
                  onChanged: (value) {
                    if (value != null) setState(() => _categoria = value);
                  },
                ),
                const SizedBox(height: 14),
                AppPickerField(
                  label: 'Data',
                  value: formatDate(_data),
                  icon: Icons.calendar_today_outlined,
                  onTap: _escolherData,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _observacao,
                  maxLines: 3,
                  textCapitalization: TextCapitalization.sentences,
                  decoration: const InputDecoration(
                    labelText: 'Observação (opcional)',
                    alignLabelWithHint: true,
                  ),
                ),
                const SizedBox(height: 20),
                AppSubmitButton(
                  label: 'Salvar lançamento',
                  loadingLabel: 'Salvando...',
                  isLoading: _salvando,
                  onPressed: _salvar,
                ),
              ],
            ),
          ),
        ),
      );
}

double? _parseValue(String value) {
  var normalized = value.trim().replaceAll(' ', '');
  if (normalized.contains(',')) {
    normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
  }
  return double.tryParse(normalized);
}
