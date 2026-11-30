import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'controllers/despesas_controller.dart';
import 'core/app_formatters.dart';
import 'despesa_form.dart';
import 'models/despesa_model.dart';
import 'widgets/widgets.dart';

class Despesas extends StatefulWidget {
  const Despesas({super.key});

  @override
  State<Despesas> createState() => _DespesasState();
}

class _DespesasState extends State<Despesas> {
  final _controller = DespesasController();
  DateTime _mes = DateTime(DateTime.now().year, DateTime.now().month);

  void _mudarMes(int deslocamento) {
    setState(() => _mes = DateTime(_mes.year, _mes.month + deslocamento));
  }

  Future<void> _abrirFormulario([Despesa? despesa]) async {
    final salva = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.white,
      builder: (_) => DespesaForm(
        controller: _controller,
        despesa: despesa,
      ),
    );
    if (salva == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(despesa == null
              ? 'Lançamento cadastrado com sucesso.'
              : 'Lançamento atualizado com sucesso.'),
        ),
      );
    }
  }

  Future<void> _excluir(Despesa despesa) async {
    final confirmou = await showConfirmationDialog(
      context,
      title: 'Excluir lançamento?',
      message:
          '${despesa.categoria.label} de ${formatCurrency(despesa.valor)} será removido permanentemente.',
    );
    if (confirmou != true || !mounted) return;
    try {
      await _controller.excluir(despesa.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Lançamento excluído.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
              content: Text('Não foi possível excluir o lançamento.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
        currentIndex: 6,
        eyebrow: 'Controle financeiro',
        title: 'Financeiro',
        subtitle:
            'Registre entradas de eventos e despesas para acompanhar o resultado do mês.',
        maxWidth: 1100,
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _abrirFormulario,
          icon: const Icon(Icons.add),
          label: const Text('Novo lançamento'),
        ),
        child: _conteudoConectado(),
      );

  Widget _conteudoConectado() {
    return Column(
      children: [
        _SeletorMes(
          mes: _mes,
          onAnterior: () => _mudarMes(-1),
          onProximo: () => _mudarMes(1),
        ),
        const SizedBox(height: 18),
        StreamBuilder<List<Despesa>>(
          stream: _controller.observarMes(_mes),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const AppStateCard(
                icon: Icons.storage_outlined,
                title: 'Não foi possível carregar os lançamentos',
                message: 'Confira a conexão com a internet e tente novamente.',
              );
            }
            if (!snapshot.hasData) return const AppLoadingIndicator();
            final despesas = snapshot.data!;
            final resumo = ResumoDespesas(despesas);
            return Column(
              children: [
                _Indicadores(resumo: resumo),
                const SizedBox(height: 18),
                LayoutBuilder(builder: (context, constraints) {
                  final wide = constraints.maxWidth >= 800;
                  final grafico = _GraficoCategorias(resumo: resumo);
                  final historico = _Historico(
                    despesas: despesas,
                    onEditar: _abrirFormulario,
                    onExcluir: _excluir,
                  );
                  if (!wide) {
                    return Column(children: [
                      grafico,
                      const SizedBox(height: 18),
                      historico,
                    ]);
                  }
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 4, child: grafico),
                      const SizedBox(width: 18),
                      Expanded(flex: 6, child: historico),
                    ],
                  );
                }),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _SeletorMes extends StatelessWidget {
  const _SeletorMes({
    required this.mes,
    required this.onAnterior,
    required this.onProximo,
  });

  final DateTime mes;
  final VoidCallback onAnterior;
  final VoidCallback onProximo;

  @override
  Widget build(BuildContext context) => Card(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          child: Row(children: [
            IconButton(
                tooltip: 'Mês anterior',
                onPressed: onAnterior,
                icon: const Icon(Icons.chevron_left)),
            Expanded(
              child: Text(
                _nomeMes(mes),
                textAlign: TextAlign.center,
                style: const TextStyle(
                    color: AppColors.ink,
                    fontSize: 17,
                    fontWeight: FontWeight.w800),
              ),
            ),
            IconButton(
                tooltip: 'Próximo mês',
                onPressed: onProximo,
                icon: const Icon(Icons.chevron_right)),
          ]),
        ),
      );
}

class _Indicadores extends StatelessWidget {
  const _Indicadores({required this.resumo});

  final ResumoDespesas resumo;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth >= 900
          ? (constraints.maxWidth - 54) / 4
          : constraints.maxWidth >= 580
              ? (constraints.maxWidth - 18) / 2
              : constraints.maxWidth;
      return Wrap(
        spacing: 18,
        runSpacing: 12,
        children: [
          _IndicadorCard(
            width: width,
            icon: Icons.trending_up,
            label: 'Entradas',
            value: formatCurrency(resumo.totalEntradas),
            color: AppColors.green,
          ),
          _IndicadorCard(
            width: width,
            icon: Icons.trending_down,
            label: 'Despesas',
            value: formatCurrency(resumo.total),
            color: AppColors.red,
          ),
          _IndicadorCard(
            width: width,
            icon: Icons.account_balance_wallet_outlined,
            label: 'Saldo do mês',
            value: formatCurrency(resumo.saldo),
            color: resumo.saldo >= 0 ? AppColors.green : AppColors.red,
          ),
          _IndicadorCard(
            width: width,
            icon: Icons.receipt_long_outlined,
            label: 'Movimentações',
            value: '${resumo.quantidade} lançamento(s)',
            color: AppColors.blue,
          ),
        ],
      );
    });
  }
}

class _IndicadorCard extends StatelessWidget {
  const _IndicadorCard({
    required this.width,
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  final double width;
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  @override
  Widget build(BuildContext context) => SizedBox(
        width: width,
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(children: [
              Container(
                padding: const EdgeInsets.all(11),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: .1),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Icon(icon, color: color),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label,
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 12)),
                    const SizedBox(height: 3),
                    Text(value,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            color: AppColors.ink,
                            fontSize: 17,
                            fontWeight: FontWeight.w900)),
                  ],
                ),
              ),
            ]),
          ),
        ),
      );
}

class _GraficoCategorias extends StatelessWidget {
  const _GraficoCategorias({required this.resumo});

  final ResumoDespesas resumo;

  @override
  Widget build(BuildContext context) {
    final items = resumo.porCategoria.entries
        .where((item) => item.value > 0)
        .toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Gastos por categoria',
              style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 5),
          const Text('Participação de cada categoria no total do mês.'),
          const SizedBox(height: 22),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 32),
              child: Center(child: Text('Nenhum gasto neste mês.')),
            )
          else
            ...items.map((item) {
              final percent =
                  resumo.total == 0 ? 0.0 : item.value / resumo.total;
              final color = item.key.color;
              return Padding(
                padding: const EdgeInsets.only(bottom: 17),
                child: Column(children: [
                  Row(children: [
                    Icon(item.key.icon, color: color, size: 18),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(item.key.label,
                          style: const TextStyle(fontWeight: FontWeight.w700)),
                    ),
                    Text(formatCurrency(item.value),
                        style: const TextStyle(
                            color: AppColors.ink, fontWeight: FontWeight.w800)),
                  ]),
                  const SizedBox(height: 8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      minHeight: 9,
                      value: percent,
                      color: color,
                      backgroundColor: color.withValues(alpha: .12),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Align(
                    alignment: Alignment.centerRight,
                    child: Text('${(percent * 100).toStringAsFixed(1)}%',
                        style: const TextStyle(
                            color: AppColors.muted, fontSize: 11)),
                  ),
                ]),
              );
            }),
        ]),
      ),
    );
  }
}

class _Historico extends StatefulWidget {
  const _Historico({
    required this.despesas,
    required this.onEditar,
    required this.onExcluir,
  });

  final List<Despesa> despesas;
  final ValueChanged<Despesa> onEditar;
  final ValueChanged<Despesa> onExcluir;

  @override
  State<_Historico> createState() => _HistoricoState();
}

class _HistoricoState extends State<_Historico> {
  int _categoriaSelecionada = 0;

  @override
  Widget build(BuildContext context) {
    const categorias = CategoriaDespesa.values;
    final lancamentos = _categoriaSelecionada == 0
        ? widget.despesas
        : widget.despesas
            .where((item) =>
                item.categoria == categorias[_categoriaSelecionada - 1])
            .toList();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(22),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('Lançamentos', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 5),
          const Text('Selecione uma categoria e toque para editar.'),
          const SizedBox(height: 14),
          DefaultTabController(
            length: categorias.length + 1,
            initialIndex: _categoriaSelecionada,
            child: TabBar(
              isScrollable: true,
              tabAlignment: TabAlignment.start,
              onTap: (index) => setState(() => _categoriaSelecionada = index),
              tabs: [
                const Tab(text: 'Todos'),
                ...categorias.map((categoria) => Tab(text: categoria.label)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (lancamentos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 42),
              child: Center(
                child: Column(children: [
                  Icon(Icons.receipt_long_outlined,
                      color: AppColors.muted, size: 36),
                  SizedBox(height: 10),
                  Text('Nenhum lançamento nesta categoria.'),
                ]),
              ),
            )
          else
            ...lancamentos.map((despesa) => Column(children: [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    onTap: () => widget.onEditar(despesa),
                    leading: CircleAvatar(
                      backgroundColor:
                          despesa.categoria.color.withValues(alpha: .12),
                      child: Icon(despesa.categoria.icon,
                          color: despesa.categoria.color, size: 20),
                    ),
                    title: Text(despesa.categoria.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.w800)),
                    subtitle: Text(
                        '${despesa.tipo.label} · ${formatDate(despesa.data)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                            '${despesa.tipo == TipoLancamento.entrada ? '+' : '-'} ${formatCurrency(despesa.valor)}',
                            style: TextStyle(
                                color: despesa.tipo == TipoLancamento.entrada
                                    ? AppColors.green
                                    : AppColors.red,
                                fontWeight: FontWeight.w900)),
                        IconButton(
                          tooltip: 'Excluir',
                          onPressed: () => widget.onExcluir(despesa),
                          icon: const Icon(Icons.delete_outline, size: 20),
                        ),
                      ],
                    ),
                  ),
                  if (despesa != lancamentos.last) const Divider(height: 1),
                ])),
        ]),
      ),
    );
  }
}

extension on CategoriaDespesa {
  IconData get icon => switch (this) {
        CategoriaDespesa.eventos => Icons.celebration_outlined,
        CategoriaDespesa.ingredientes => Icons.shopping_basket_outlined,
        CategoriaDespesa.bebidas => Icons.local_drink_outlined,
        CategoriaDespesa.equipe => Icons.groups_outlined,
        CategoriaDespesa.transporte => Icons.local_shipping_outlined,
        CategoriaDespesa.equipamentos => Icons.kitchen_outlined,
        CategoriaDespesa.marketing => Icons.campaign_outlined,
        CategoriaDespesa.taxas => Icons.account_balance_outlined,
        CategoriaDespesa.outros => Icons.more_horiz,
      };

  Color get color => switch (this) {
        CategoriaDespesa.eventos => AppColors.green,
        CategoriaDespesa.ingredientes => AppColors.red,
        CategoriaDespesa.bebidas => AppColors.blue,
        CategoriaDespesa.equipe => AppColors.green,
        CategoriaDespesa.transporte => AppColors.orange,
        CategoriaDespesa.equipamentos => AppColors.purple,
        CategoriaDespesa.marketing => AppColors.pink,
        CategoriaDespesa.taxas => AppColors.slate,
        CategoriaDespesa.outros => AppColors.brown,
      };
}

String _nomeMes(DateTime data) {
  const meses = [
    'Janeiro',
    'Fevereiro',
    'Março',
    'Abril',
    'Maio',
    'Junho',
    'Julho',
    'Agosto',
    'Setembro',
    'Outubro',
    'Novembro',
    'Dezembro',
  ];
  return '${meses[data.month - 1]} de ${data.year}';
}
