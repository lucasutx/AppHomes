import 'package:flutter/material.dart';

import 'app_shell.dart';
import 'app_theme.dart';
import 'produto_validade_model.dart';
import 'produtos_validade_repository.dart';

class Validades extends StatefulWidget {
  const Validades({super.key});

  @override
  State<Validades> createState() => _ValidadesState();
}

class _ValidadesState extends State<Validades> {
  final _repository = ProdutosValidadeRepository();

  Future<void> _abrirFormulario([ProdutoValidade? produto]) async {
    final salvo = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (_) => _ProdutoForm(repository: _repository, produto: produto),
    );
    if (salvo == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(produto == null
            ? 'Produto cadastrado com sucesso.'
            : 'Produto atualizado com sucesso.'),
      ));
    }
  }

  Future<void> _excluir(ProdutoValidade produto) async {
    final confirmou = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir produto?'),
        content: Text('${produto.nome} será removido da lista de validades.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Excluir'),
          ),
        ],
      ),
    );
    if (confirmou != true || !mounted) return;
    try {
      await _repository.excluir(produto.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Produto excluído.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível excluir o produto.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => AppShell(
        currentIndex: 7,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _abrirFormulario,
          icon: const Icon(Icons.add),
          label: const Text('Novo produto'),
        ),
        child: CustomScrollView(slivers: [
          const SliverToBoxAdapter(
            child: PageHeader(
              eyebrow: 'Controle de estoque',
              title: 'Validade dos produtos',
              subtitle:
                  'Cadastre os ingredientes e veja rapidamente o que precisa ser usado primeiro.',
            ),
          ),
          SliverToBoxAdapter(
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 900),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 24, 20, 110),
                  child: StreamBuilder<List<ProdutoValidade>>(
                    stream: _repository.observar(),
                    builder: (context, snapshot) {
                      if (snapshot.hasError) {
                        return const _EstadoMensagem(
                          icon: Icons.cloud_off_outlined,
                          titulo: 'Não foi possível carregar os produtos',
                          texto:
                              'Confira a conexão com a internet e tente novamente.',
                        );
                      }
                      if (!snapshot.hasData) {
                        return const Padding(
                          padding: EdgeInsets.all(48),
                          child: CircularProgressIndicator(),
                        );
                      }
                      final produtos = snapshot.data!;
                      if (produtos.isEmpty) {
                        return _EstadoMensagem(
                          icon: Icons.inventory_2_outlined,
                          titulo: 'Nenhum produto cadastrado',
                          texto:
                              'Toque em “Novo produto” para começar o controle de validades.',
                          acao: FilledButton.icon(
                            onPressed: _abrirFormulario,
                            icon: const Icon(Icons.add),
                            label: const Text('Cadastrar produto'),
                          ),
                        );
                      }
                      return _Conteudo(
                        produtos: produtos,
                        onEditar: _abrirFormulario,
                        onExcluir: _excluir,
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ]),
      );
}

class _Conteudo extends StatelessWidget {
  const _Conteudo({
    required this.produtos,
    required this.onEditar,
    required this.onExcluir,
  });

  final List<ProdutoValidade> produtos;
  final ValueChanged<ProdutoValidade> onEditar;
  final ValueChanged<ProdutoValidade> onExcluir;

  @override
  Widget build(BuildContext context) {
    final vencidos =
        produtos.where((p) => p.status() == StatusValidade.vencido).length;
    final proximos =
        produtos.where((p) => p.status() == StatusValidade.proximo).length;
    final emDia = produtos.length - vencidos - proximos;

    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (vencidos + proximos > 0) ...[
        _Alerta(vencidos: vencidos, proximos: proximos),
        const SizedBox(height: 16),
      ],
      LayoutBuilder(builder: (context, constraints) {
        final cards = [
          _ResumoCard(
            label: 'Vencidos',
            valor: vencidos,
            icon: Icons.error_outline_rounded,
            color: AppColors.darkRed,
          ),
          _ResumoCard(
            label: 'Até 7 dias',
            valor: proximos,
            icon: Icons.notifications_active_outlined,
            color: const Color(0xFF9A5700),
          ),
          _ResumoCard(
            label: 'Em dia',
            valor: emDia,
            icon: Icons.check_circle_outline_rounded,
            color: AppColors.green,
          ),
        ];
        if (constraints.maxWidth < 620) {
          return Column(
            children: cards
                .map((card) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: card,
                    ))
                .toList(),
          );
        }
        return Row(
          children: cards
              .map((card) => Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 5),
                      child: card,
                    ),
                  ))
              .toList(),
        );
      }),
      const SizedBox(height: 20),
      Text('Produtos por validade',
          style: Theme.of(context).textTheme.titleLarge),
      const SizedBox(height: 6),
      const Text('Os itens com vencimento mais próximo aparecem primeiro.'),
      const SizedBox(height: 14),
      ...produtos.map((produto) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _ProdutoCard(
              produto: produto,
              onEditar: () => onEditar(produto),
              onExcluir: () => onExcluir(produto),
            ),
          )),
    ]);
  }
}

class _Alerta extends StatelessWidget {
  const _Alerta({required this.vencidos, required this.proximos});

  final int vencidos;
  final int proximos;

  @override
  Widget build(BuildContext context) {
    final mensagem = vencidos > 0
        ? '$vencidos ${vencidos == 1 ? 'produto está vencido' : 'produtos estão vencidos'}${proximos > 0 ? ' e $proximos vencem em até 7 dias' : ''}.'
        : '$proximos ${proximos == 1 ? 'produto vence' : 'produtos vencem'} em até 7 dias.';
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: const Color(0xFFFFF0DC),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: const Color(0xFFF0B96E)),
        ),
        child: Row(children: [
          const Icon(Icons.warning_amber_rounded,
              color: Color(0xFF8A4D00), size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              mensagem,
              style: const TextStyle(
                color: Color(0xFF663900),
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ]),
      ),
    );
  }
}

class _ResumoCard extends StatelessWidget {
  const _ResumoCard({
    required this.label,
    required this.valor,
    required this.icon,
    required this.color,
  });

  final String label;
  final int valor;
  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(width: 12),
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('$valor',
                  style: Theme.of(context)
                      .textTheme
                      .titleLarge
                      ?.copyWith(color: color)),
              Text(label),
            ]),
          ]),
        ),
      );
}

class _ProdutoCard extends StatelessWidget {
  const _ProdutoCard({
    required this.produto,
    required this.onEditar,
    required this.onExcluir,
  });

  final ProdutoValidade produto;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  @override
  Widget build(BuildContext context) {
    final status = produto.status();
    final statusColor = switch (status) {
      StatusValidade.vencido => AppColors.darkRed,
      StatusValidade.proximo => const Color(0xFF8A4D00),
      StatusValidade.emDia => AppColors.green,
    };
    return Card(
      child: InkWell(
        onTap: onEditar,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Row(children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: AppColors.warm,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Icon(_iconeCategoria(produto.categoria),
                  color: AppColors.ink),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(produto.nome,
                      style: const TextStyle(
                          fontSize: 16, fontWeight: FontWeight.w800)),
                  const SizedBox(height: 3),
                  Text(
                    '${produto.categoria.label} • Validade: ${_formatarData(produto.validade)}',
                  ),
                  const SizedBox(height: 7),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: statusColor.withValues(alpha: .1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      _textoStatus(produto),
                      style: TextStyle(
                        color: statusColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Ações de ${produto.nome}',
              onSelected: (value) =>
                  value == 'editar' ? onEditar() : onExcluir(),
              itemBuilder: (_) => const [
                PopupMenuItem(
                  value: 'editar',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Editar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'excluir',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Excluir'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ]),
        ),
      ),
    );
  }
}

class _ProdutoForm extends StatefulWidget {
  const _ProdutoForm({required this.repository, this.produto});

  final ProdutosValidadeRepository repository;
  final ProdutoValidade? produto;

  @override
  State<_ProdutoForm> createState() => _ProdutoFormState();
}

class _ProdutoFormState extends State<_ProdutoForm> {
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
      await widget.repository.salvar(ProdutoValidade(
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
                InkWell(
                  onTap: _escolherData,
                  borderRadius: BorderRadius.circular(16),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Data de validade',
                      prefixIcon: Icon(Icons.event_outlined),
                    ),
                    child: Text(_formatarData(_validade)),
                  ),
                ),
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    onPressed: _salvando ? null : _salvar,
                    icon: _salvando
                        ? const SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : const Icon(Icons.save_outlined),
                    label: Text(_salvando ? 'Salvando...' : 'Salvar produto'),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}

class _EstadoMensagem extends StatelessWidget {
  const _EstadoMensagem({
    required this.icon,
    required this.titulo,
    required this.texto,
    this.acao,
  });

  final IconData icon;
  final String titulo;
  final String texto;
  final Widget? acao;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.all(32),
          child: Column(children: [
            Icon(icon, size: 48, color: AppColors.muted),
            const SizedBox(height: 14),
            Text(titulo,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 6),
            Text(texto, textAlign: TextAlign.center),
            if (acao != null) ...[
              const SizedBox(height: 20),
              acao!,
            ],
          ]),
        ),
      );
}

IconData _iconeCategoria(CategoriaProduto categoria) => switch (categoria) {
      CategoriaProduto.laticinios => Icons.egg_alt_outlined,
      CategoriaProduto.carnes => Icons.kebab_dining_outlined,
      CategoriaProduto.vegetais => Icons.eco_outlined,
      CategoriaProduto.massas => Icons.bakery_dining_outlined,
      CategoriaProduto.molhos => Icons.water_drop_outlined,
      CategoriaProduto.bebidas => Icons.local_drink_outlined,
      CategoriaProduto.outros => Icons.inventory_2_outlined,
    };

String _formatarData(DateTime data) =>
    '${data.day.toString().padLeft(2, '0')}/${data.month.toString().padLeft(2, '0')}/${data.year}';

String _textoStatus(ProdutoValidade produto) {
  final dias = produto.diasRestantes();
  if (dias < -1) return 'Vencido há ${-dias} dias';
  if (dias == -1) return 'Vencido ontem';
  if (dias == 0) return 'Vence hoje';
  if (dias == 1) return 'Vence amanhã';
  if (dias <= 7) return 'Vence em $dias dias';
  return 'Em dia';
}
