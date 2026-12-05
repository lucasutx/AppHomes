import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_application_1/app_theme.dart';
import 'package:flutter_application_1/contrato_form.dart';
import 'package:flutter_application_1/controllers/orcamento_controller.dart';
import 'package:flutter_application_1/models/orcamento_model.dart';
import 'package:flutter_application_1/orcamento.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('calcula bebida, exporta orçamento e abre contrato no celular',
      (tester) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    Uint8List? pdfCompartilhado;
    const channel = MethodChannel('net.nfet.printing');
    tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(channel,
        (call) async {
      if (call.method == 'sharePdf') {
        pdfCompartilhado = call.arguments['doc'] as Uint8List;
        return 1;
      }
      return null;
    });
    addTearDown(() => tester.binding.defaultBinaryMessenger
        .setMockMethodCallHandler(channel, null));

    await tester.pumpWidget(
        MaterialApp(theme: buildAppTheme(), home: const Orcamento()));
    final campos = find.byType(TextFormField);
    await tester.enterText(campos.at(1), 'Cliente de Teste');
    await tester.enterText(campos.at(2), '20/12/2026');
    await tester.ensureVisible(find.text('Incluir garçom de bebida'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Incluir garçom de bebida'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Calcular orçamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calcular orçamento'));
    await tester.pumpAndSettle();
    expect(find.text(r'R$ 2.570,00'), findsOneWidget);
    expect(find.textContaining('1 garçom(ns) de bebida ×'), findsOneWidget);

    await tester.ensureVisible(find.text('Compartilhar PDF (WhatsApp)'));
    await tester.pumpAndSettle();
    await tester.runAsync(() async {
      await tester.tap(find.text('Compartilhar PDF (WhatsApp)'));
      // Aguarda a geração real, incluindo o carregamento dos cardápios.
      for (var i = 0; i < 100 && pdfCompartilhado == null; i++) {
        await Future<void>.delayed(const Duration(milliseconds: 50));
      }
    });
    expect(pdfCompartilhado, isNotNull);
    expect(String.fromCharCodes(pdfCompartilhado!.take(5)), '%PDF-');
    await tester.runAsync(() async {
      final dir = Directory('build/contrato-qa')..createSync(recursive: true);
      await File('${dir.path}/orcamento.pdf').writeAsBytes(pdfCompartilhado!);
    });

    await tester.ensureVisible(find.text('Gerar contrato'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gerar contrato'));
    await tester.pumpAndSettle();
    expect(find.byType(ContratoForm), findsOneWidget);
    expect(find.text('Cliente de Teste'), findsOneWidget);
    expect(find.text('20/12/2026'), findsOneWidget);
    expect(tester.takeException(), isNull);

    await tester.ensureVisible(find.text('Gerar contrato em PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gerar contrato em PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Preencha RG ou CPF'), findsOneWidget);
    expect(find.text('Selecione o horário de início'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Incluir garçom de bebida'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Incluir garçom de bebida'));
    await tester.pumpAndSettle();
    expect(find.text('Gerar contrato'), findsNothing);
    await tester.ensureVisible(find.text('Calcular orçamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calcular orçamento'));
    await tester.pumpAndSettle();
    expect(find.text(r'R$ 2.420,00'), findsOneWidget);
    await tester.ensureVisible(find.byType(TextFormField).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, '51');
    await tester.pumpAndSettle();
    expect(find.text('Gerar contrato'), findsNothing);
    await tester.enterText(find.byType(TextFormField).first, '29');
    await tester.ensureVisible(find.text('Calcular orçamento'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calcular orçamento'));
    await tester.pumpAndSettle();
    expect(find.text(r'29 pessoas × R$ 48,00'), findsOneWidget);
    expect(find.text(r'R$ 1.562,00'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('contrato pede nova data se a data informada não existir',
      (tester) async {
    await tester.pumpWidget(MaterialApp(
      theme: buildAppTheme(),
      home: ContratoForm(
        resultado: OrcamentoController.calcular(30, RegiaoEvento.betim),
        dataEvento: '31/02/2026',
      ),
    ));
    expect(find.text('Selecionar data'), findsOneWidget);
    await tester.ensureVisible(find.text('Gerar contrato em PDF'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Gerar contrato em PDF'));
    await tester.pumpAndSettle();
    expect(find.text('Selecione a data do evento'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
