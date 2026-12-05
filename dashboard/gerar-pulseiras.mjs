// Gera as pulseiras da demonstração: cadastra vários números de atendimento no
// Firestore (coleção `patients`) e cria a folha de QR codes para imprimir.
//
// Cada pulseira tem um número de 6 dígitos (o mesmo ID do documento em `patients`)
// e um QR code que contém só esse número. No app, a pessoa digita o número ou lê
// o QR e informa o próprio nome; o cadastro ("Convidado") serve só de base.
//
// Uso (no computador do administrador, na pasta do projeto):
//   1. npm install firebase-admin qrcode
//   2. Chave do Firebase: Console > Configurações do projeto > Contas de serviço >
//      "Gerar nova chave privada" -> salve como serviceAccount.json (NUNCA envie ao GitHub).
//   3. Cadastrar e gerar a folha (ex.: 30 pulseiras):
//        node dashboard/gerar-pulseiras.mjs serviceAccount.json 30
//
// Opções:
//   --inicio 800001   primeiro número (padrão: 900001)
//   --saida pasta     pasta onde salvar pulseiras.html e pulseiras.csv (padrão: pasta atual)
//   --simular         só gera a folha, sem mexer no Firestore (não precisa da chave):
//                       node dashboard/gerar-pulseiras.mjs --simular 30
//
// Rodar de novo é seguro: números que já existem no Firestore são mantidos.
// Depois abra pulseiras.html no navegador e imprima (Ctrl+P).

import { readFileSync, writeFileSync, mkdirSync } from 'node:fs';
import { join } from 'node:path';
import QRCode from 'qrcode';

const args = process.argv.slice(2);
const optionNames = ['--inicio', '--saida'];

const option = (name, fallback) => {
  const i = args.indexOf(name);
  return i >= 0 && args[i + 1] ? args[i + 1] : fallback;
};
const positional = args.filter(
  (a, i) => !a.startsWith('--') && !optionNames.includes(args[i - 1]),
);

const simulate = args.includes('--simular');
const keyPath = simulate ? null : positional[0];
const count = Number(simulate ? positional[0] : positional[1]);
const start = Number(option('--inicio', '900001'));
const outDir = option('--saida', '.');

const usage =
  'Uso: node dashboard/gerar-pulseiras.mjs <serviceAccount.json> <quantidade> [--inicio 900001] [--saida pasta]\n' +
  '     node dashboard/gerar-pulseiras.mjs --simular <quantidade>';

if ((!simulate && !keyPath) || !Number.isInteger(count) || count < 1 || count > 500) {
  console.error(`Informe a quantidade de pulseiras (1 a 500).\n${usage}`);
  process.exit(1);
}
if (!Number.isInteger(start) || start < 100000 || start + count - 1 > 999999) {
  console.error('O número inicial precisa ter 6 dígitos e a faixa toda deve caber em 6 dígitos.');
  process.exit(1);
}

const pad = Math.max(2, String(count).length);
const bands = Array.from({ length: count }, (_, i) => ({
  number: String(start + i),
  bed: `P-${String(i + 1).padStart(pad, '0')}`,
}));

// 1) Cadastro no Firestore (create falha se o número já existe: nada é sobrescrito)
let created = 0;
let existing = 0;
if (!simulate) {
  const { initializeApp, cert } = await import('firebase-admin/app');
  const { getFirestore, Timestamp } = await import('firebase-admin/firestore');
  initializeApp({ credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))) });
  const db = getFirestore();

  for (const band of bands) {
    try {
      await db.collection('patients').doc(band.number).create({
        attendanceNumber: band.number,
        name: 'Convidado',
        bed: band.bed,
        admissionDate: Timestamp.now(),
      });
      created++;
    } catch (e) {
      const alreadyExists = e.code === 6 || String(e.code).includes('already-exists');
      if (!alreadyExists) throw e;
      existing++;
    }
  }
}

// 2) Folha de QR codes para imprimir
const cards = [];
for (const band of bands) {
  const raw = await QRCode.toString(band.number, {
    type: 'svg',
    margin: 1,
    errorCorrectionLevel: 'M',
  });
  const svg = raw.replace(/^<\?xml[^>]*\?>\s*/, '').trim(); // sem a declaração XML dentro do HTML
  cards.push(`    <div class="card">
      <div class="qr">${svg}</div>
      <div class="num">${band.number}</div>
      <div class="bed">Leito ${band.bed}</div>
    </div>`);
}

const html = `<!doctype html>
<html lang="pt-BR">
<head>
  <meta charset="utf-8">
  <title>Pulseiras AcolheMed</title>
  <style>
    @page { size: A4; margin: 10mm; }
    body { font-family: Arial, Helvetica, sans-serif; margin: 0; padding: 12px; color: #111; }
    .help { margin: 0 0 12px; font-size: 14px; }
    .grid { display: grid; grid-template-columns: repeat(4, 45mm); gap: 0; }
    .card { box-sizing: border-box; width: 45mm; padding: 3mm; text-align: center;
            border: 0.3mm dashed #999; break-inside: avoid; page-break-inside: avoid; }
    .qr svg { width: 34mm; height: 34mm; display: block; margin: 0 auto; }
    .num { font-size: 15pt; font-weight: 700; letter-spacing: 2px; margin-top: 1mm; }
    .bed { font-size: 8pt; color: #555; margin-top: 1mm; }
    @media print { .help { display: none; } body { padding: 0; } }
  </style>
</head>
<body>
  <p class="help">${count} pulseiras (${bands[0].number} a ${bands[count - 1].number}). Imprima com Ctrl+P, em tamanho real (100%), e recorte nas linhas tracejadas.</p>
  <div class="grid">
${cards.join('\n')}
  </div>
</body>
</html>
`;

const csv =
  '﻿numero;leito\n' + bands.map((b) => `${b.number};${b.bed}`).join('\n') + '\n';

mkdirSync(outDir, { recursive: true });
writeFileSync(join(outDir, 'pulseiras.html'), html);
writeFileSync(join(outDir, 'pulseiras.csv'), csv);

if (simulate) {
  console.log('Modo simulação: o Firestore NÃO foi alterado.');
} else {
  console.log(`Firestore: ${created} cadastradas, ${existing} já existiam (mantidas).`);
}
console.log(`Números: ${bands[0].number} a ${bands[count - 1].number}`);
console.log(`Arquivos: ${join(outDir, 'pulseiras.html')} e ${join(outDir, 'pulseiras.csv')}`);
