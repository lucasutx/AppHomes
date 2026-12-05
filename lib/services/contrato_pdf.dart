import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/app_formatters.dart';
import '../models/contrato_model.dart';

Future<Uint8List> criarContratoPdf(Contrato contrato,
    {PdfPageFormat format = PdfPageFormat.a4}) async {
  final pdf = pw.Document(
    title: 'Contrato de prestação de serviços de buffet - Homes Pizzaria',
    author: 'Homes Pizzaria',
  );
  const normal = pw.TextStyle(fontSize: 11, lineSpacing: 3);
  final bold = pw.TextStyle(fontSize: 11, fontWeight: pw.FontWeight.bold);

  pw.Widget paragrafo(String texto) => pw.Padding(
        padding: const pw.EdgeInsets.only(bottom: 12),
        child: pw.Text(texto, style: normal, textAlign: pw.TextAlign.justify),
      );

  pdf.addPage(pw.MultiPage(
    pageFormat: format,
    margin: const pw.EdgeInsets.all(45),
    footer: (context) => pw.Align(
      alignment: pw.Alignment.centerRight,
      child: pw.Text('${context.pageNumber} / ${context.pagesCount}',
          style: const pw.TextStyle(fontSize: 9, color: PdfColors.grey700)),
    ),
    build: (_) => [
      pw.Text('CONTRATO DE PRESTAÇÃO DE SERVIÇOS DE BUFFET',
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(fontSize: 14, fontWeight: pw.FontWeight.bold)),
      pw.SizedBox(height: 8),
      pw.Center(child: pw.Text('HOMES PIZZARIA', style: bold)),
      pw.SizedBox(height: 24),
      pw.Text('IDENTIFICAÇÃO DAS PARTES CONTRATANTES', style: bold),
      pw.SizedBox(height: 12),
      paragrafo('CONTRATANTE: ${contrato.nomeCliente}, documento de identidade '
          '(RG ou CPF): ${contrato.documentoCliente}, residente em '
          '${contrato.enderecoCliente}.'),
      paragrafo('CONTRATADA: ${Contrato.identificacaoContratada}'),
      paragrafo('As partes acima identificadas têm entre si justo e acertado '
          'o presente contrato de rodízio de pizzas, pelo preço, forma e '
          'termo de pagamento descritos no presente instrumento.'),
      ...contrato.clausulas.map(paragrafo),
      pw.SizedBox(height: 6),
      pw.Text('DO FORO', style: bold),
      pw.SizedBox(height: 12),
      paragrafo('Para dirimir quaisquer controvérsias oriundas do presente '
          'contrato, as partes elegem o Foro da Comarca de Belo Horizonte.'),
      paragrafo('Por estarem assim justos e contratados, firmam o presente '
          'instrumento em duas vias de igual teor.'),
      pw.Column(crossAxisAlignment: pw.CrossAxisAlignment.start, children: [
        pw.Text('Belo Horizonte, ${formatDate(contrato.dataContrato)}.',
            style: normal),
        pw.SizedBox(height: 25),
        pw.Text('Contratante: ${contrato.nomeCliente}', style: normal),
        pw.SizedBox(height: 25),
        pw.Text('____________________________________', style: normal),
        pw.Text('Assinatura da contratante', style: normal),
        pw.SizedBox(height: 25),
        pw.Text('Contratada (Homes Pizzaria): ${Contrato.nomeContratada}',
            style: normal),
        pw.SizedBox(height: 25),
        pw.Text(Contrato.nomeContratada,
            style: pw.TextStyle(fontSize: 12, fontStyle: pw.FontStyle.italic)),
        pw.Text('____________________________________', style: normal),
        pw.Text('Assinatura da contratada', style: normal),
      ]),
    ],
  ));
  return pdf.save();
}
