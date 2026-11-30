import 'package:flutter/material.dart';

import 'app_theme.dart';
import 'controllers/eventos_controller.dart';
import 'core/app_formatters.dart';
import 'evento_form.dart';
import 'models/evento_model.dart';
import 'widgets/widgets.dart';

class EventosAgenda extends StatefulWidget {
  const EventosAgenda({super.key});

  @override
  State<EventosAgenda> createState() => _EventosAgendaState();
}

class _EventosAgendaState extends State<EventosAgenda> {
  final _controller = EventosController();

  Future<void> _abrirFormulario([Evento? evento]) async {
    final salvo = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (_) => EventoForm(
          controller: _controller,
          evento: evento,
        ),
      ),
    );
    if (salvo == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              evento == null ? 'Evento cadastrado.' : 'Evento atualizado.'),
        ),
      );
    }
  }

  Future<void> _excluir(Evento evento) async {
    final confirmou = await showConfirmationDialog(
      context,
      title: 'Excluir evento?',
      message:
          'O evento de ${evento.nome}, em ${formatDate(evento.dataHora)}, será removido permanentemente.',
    );
    if (confirmou != true || !mounted) return;
    try {
      await _controller.excluir(evento.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Evento excluído.')),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Não foi possível excluir o evento.')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) => AppPage(
        currentIndex: 5,
        eyebrow: 'Organização',
        title: 'Agenda de eventos',
        subtitle:
            'Consulte os próximos eventos e mantenha os dados de cada cliente organizados.',
        floatingActionButton: FloatingActionButton.extended(
          onPressed: _abrirFormulario,
          icon: const Icon(Icons.add),
          label: const Text('Novo evento'),
        ),
        child: StreamBuilder<List<Evento>>(
          stream: _controller.observarAgenda(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return const AppStateCard(
                icon: Icons.cloud_off_outlined,
                title: 'Não foi possível carregar a agenda',
                message: 'Confira a internet e tente novamente.',
              );
            }
            if (!snapshot.hasData) return const AppLoadingIndicator();
            final eventos = snapshot.data!;
            if (eventos.isEmpty) {
              return const AppStateCard(
                icon: Icons.event_available_outlined,
                title: 'Agenda livre',
                message: 'Nenhum evento futuro cadastrado.',
              );
            }
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Próximos eventos',
                    style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 6),
                Text('${eventos.length} evento(s) na agenda.'),
                const SizedBox(height: 18),
                ...eventos.map((evento) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _EventoCard(
                        evento: evento,
                        onEditar: () => _abrirFormulario(evento),
                        onExcluir: () => _excluir(evento),
                      ),
                    )),
              ],
            );
          },
        ),
      );
}

class _EventoCard extends StatelessWidget {
  const _EventoCard({
    required this.evento,
    required this.onEditar,
    required this.onExcluir,
  });

  final Evento evento;
  final VoidCallback onEditar;
  final VoidCallback onExcluir;

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: onEditar,
          borderRadius: BorderRadius.circular(24),
          child: Padding(
            padding: const EdgeInsets.all(18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 62,
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color: AppColors.red.withValues(alpha: .1),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Column(children: [
                    Text('${evento.dataHora.day}'.padLeft(2, '0'),
                        style: const TextStyle(
                            color: AppColors.red,
                            fontSize: 24,
                            fontWeight: FontWeight.w900)),
                    Text(_mesCurto(evento.dataHora),
                        style: const TextStyle(
                            color: AppColors.darkRed,
                            fontSize: 11,
                            fontWeight: FontWeight.w800)),
                  ]),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(evento.nome,
                          style: Theme.of(context).textTheme.titleLarge),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 16,
                        runSpacing: 7,
                        children: [
                          _Info(
                              icon: Icons.schedule_outlined,
                              texto: formatTime(evento.dataHora)),
                          _Info(
                              icon: Icons.groups_outlined,
                              texto: '${evento.convidados} convidados'),
                          _Info(
                              icon: Icons.phone_outlined,
                              texto: evento.telefone),
                        ],
                      ),
                      const SizedBox(height: 8),
                      _Info(
                          icon: Icons.location_on_outlined,
                          texto: evento.endereco),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Excluir evento',
                  onPressed: onExcluir,
                  icon: const Icon(Icons.delete_outline),
                ),
              ],
            ),
          ),
        ),
      );
}

class _Info extends StatelessWidget {
  const _Info({required this.icon, required this.texto});

  final IconData icon;
  final String texto;

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 17, color: AppColors.muted),
          const SizedBox(width: 5),
          Flexible(child: Text(texto)),
        ],
      );
}

String _mesCurto(DateTime data) => const [
      'JAN',
      'FEV',
      'MAR',
      'ABR',
      'MAI',
      'JUN',
      'JUL',
      'AGO',
      'SET',
      'OUT',
      'NOV',
      'DEZ',
    ][data.month - 1];
