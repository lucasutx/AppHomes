import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'controllers/produtos_validade_controller.dart';
import 'core/app_formatters.dart';
import 'models/produto_validade_model.dart';
import 'produto_validade_form.dart';
import 'widgets/widgets.dart';

class Validades extends StatefulWidget {
  const Validades({super.key});

  @override
  State<Validades> createState() => _ValidadesState();
}

class _ValidadesState extends State<Validades> {
  final _controller = ProdutosValidadeController();

  Future<void> _abrirFormulario([ProdutoValidade? produto]) async {
    final salvo = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (_) => ProdutoValidadeForm(
        controller: _controller,
        produto: produto,
      ),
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
    final confirmou = await showConfirmationDialog(
      context,
      title: 'Excluir produto?',
      message: '${produto.nome} será removido da lista de validades.',
    );
    if (confirmou != true || !mounted) return;
    try {
      await _controller.excluir(produto.id);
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
  Widget build(BuildContext context) => AppPage(
        currentIndex: 7,
        eyebrow: 'Controle de estoque',
        title: 'Validade dos produtos',
        subtitle:
            'Cadastre os ingredientes e veja rapidamente o que precisa ser usado primeiro.',
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _abrirFormulario,
          icon: const Icon(Icons.add),
          label: const Text('Novo produto'),
        ),
        child: StreamBuilder<List<ProdutoValidade>>(
          stream: _controller.observar(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const AppStateCard(
                icon: Icons.cloud_off_outlined,
                title: 'Não foi possível carregar os produtos',
                message: 'Confira a conexão com a internet e tente novamente.',
              );
            }
            if (!snapshot.hasData) return const AppLoadingIndicator();
            final produtos = snapshot.data!;
            if (produtos.isEmpty) {
              return AppStateCard(
                icon: Icons.inventory_2_outlined,
                title: 'Nenhum produto cadastrado',
                message:
                    'Toque em “Novo produto” para começar o controle de validades.',
                iconColor: AppColors.muted,
                action: FilledButton.icon(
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
            color: AppColors.warningStrong,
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
          color: AppColors.warningSurface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.warningBorder),
        ),
        child: Row(children: [
          const Icon(Icons.warning_amber_rounded,
              color: AppColors.warning, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              mensagem,
              style: const TextStyle(
                color: AppColors.warningText,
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
      StatusValidade.proximo => AppColors.warning,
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
                    '${produto.categoria.label} • Validade: ${formatDate(produto.validade)}',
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

IconData _iconeCategoria(CategoriaProduto categoria) => switch (categoria) {
      CategoriaProduto.laticinios => Icons.egg_alt_outlined,
      CategoriaProduto.carnes => Icons.kebab_dining_outlined,
      CategoriaProduto.vegetais => Icons.eco_outlined,
      CategoriaProduto.massas => Icons.bakery_dining_outlined,
      CategoriaProduto.molhos => Icons.water_drop_outlined,
      CategoriaProduto.bebidas => Icons.local_drink_outlined,
      CategoriaProduto.outros => Icons.inventory_2_outlined,
    };

String _textoStatus(ProdutoValidade produto) {
  final dias = produto.diasRestantes();
  if (dias < -1) return 'Vencido há ${-dias} dias';
  if (dias == -1) return 'Vencido ontem';
  if (dias == 0) return 'Vence hoje';
  if (dias == 1) return 'Vence amanhã';
  if (dias <= 7) return 'Vence em $dias dias';
  return 'Em dia';
}
