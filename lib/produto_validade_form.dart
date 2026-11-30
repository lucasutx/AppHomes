import 'package:flutter/material.dart';

import 'controllers/produtos_validade_controller.dart';
import 'core/app_formatters.dart';
import 'models/produto_validade_model.dart';
import 'widgets/widgets.dart';

class ProdutoValidadeForm extends StatefulWidget {
  const ProdutoValidadeForm({
    super.key,
    required this.controller,
    this.produto,
  });

  final ProdutosValidadeController controller;
  final ProdutoValidade? produto;

  @override
  State<ProdutoValidadeForm> createState() => _ProdutoValidadeFormState();
}

class _ProdutoValidadeFormState extends State<ProdutoValidadeForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.produto?.nome);
  late CategoriaProduto _categoria =
      widget.produto?.categoria ?? CategoriaProduto.laticinios;
  late DateTime _validade =
      widget.produto?.validade ?? DateTime.now().add(const Duration(days: 7));
  bool _salvando = false;

  @override
  void dispose() {
    _nome.dispose();
    super.dispose();
  }

  Future<void> _escolherData() async {
    final data = await showDatePicker(
      context: context,
      initialDate: _validade,
      firstDate: DateTime(2020),
      lastDate: DateTime(DateTime.now().year + 10, 12, 31),
      helpText: 'Selecione a data de validade',
    );
    if (data != null) setState(() => _validade = data);
  }

  Future<void> _salvar() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _salvando = true);
    try {
      await widget.controller.salvar(ProdutoValidade(
        id: widget.produto?.id ?? '',
        nome: _nome.text.trim(),
        categoria: _categoria,
        validade: _validade,
      ));
      if (mounted) Navigator.pop(context, true);
    } catch (_) {
      if (!mounted) return;
      setState(() => _salvando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Não foi possível salvar o produto.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => Padding(
        padding: EdgeInsets.fromLTRB(
          22,
          16,
          22,
          MediaQuery.viewInsetsOf(context).bottom + 24,
        ),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  Expanded(
                    child: Text(
                      widget.produto == null
                          ? 'Novo produto'
                          : 'Editar produto',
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
                TextFormField(
                  controller: _nome,
                  autofocus: true,
                  textCapitalization: TextCapitalization.sentences,
                  maxLength: 120,
                  decoration: const InputDecoration(
                    labelText: 'Nome do produto',
                    hintText: 'Ex.: Catupiry, cheddar ou parmesão',
                    prefixIcon: Icon(Icons.inventory_2_outlined),
                  ),
                  validator: (value) => (value ?? '').trim().length < 2
                      ? 'Informe o nome do produto'
                      : null,
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<CategoriaProduto>(
                  initialValue: _categoria,
                  decoration: const InputDecoration(
                    labelText: 'Categoria',
                    prefixIcon: Icon(Icons.category_outlined),
                  ),
                  items: CategoriaProduto.values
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
                  label: 'Data de validade',
                  value: formatDate(_validade),
                  icon: Icons.event_outlined,
                  onTap: _escolherData,
                ),
                const SizedBox(height: 20),
                AppSubmitButton(
                  label: 'Salvar produto',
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
