// Cadastra pacientes no Firestore (coleção `patients`) para a demonstração.
// O documento usa o número de atendimento (6 dígitos) como ID: é o que o
// paciente digita na tela de login do app.
//
// Uso (no computador do administrador):
//   1. Console do Firebase > Configurações do projeto > Contas de serviço >
//      "Gerar nova chave privada" -> salve como serviceAccount.json (NUNCA envie ao GitHub).
//   2. npm install firebase-admin
//   3a. Cadastrar os pacientes de demonstração:
//         node dashboard/seed-patients.mjs serviceAccount.json
//   3b. Cadastrar um paciente específico:
//         node dashboard/seed-patients.mjs serviceAccount.json 222333 "Ana Souza" 210-B
//
// Rodar de novo atualiza o mesmo paciente (não duplica).

import { readFileSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getFirestore, Timestamp } from 'firebase-admin/firestore';

const [keyPath, attendance, name, bed] = process.argv.slice(2);
if (!keyPath) {
  console.error(
    'Uso: node dashboard/seed-patients.mjs <serviceAccount.json> [numero nome leito]',
  );
  process.exit(1);
}

const daysAgo = (n) => {
  const d = new Date();
  d.setDate(d.getDate() - n);
  return d;
};

const demo = [
  { attendanceNumber: '123456', name: 'Kaio', bed: '204-A', admission: daysAgo(23) },
  { attendanceNumber: '654321', name: 'Maria', bed: '101-B', admission: daysAgo(12) },
  { attendanceNumber: '111111', name: 'João', bed: '305-C', admission: daysAgo(4) },
];

let patients = demo;
if (attendance || name || bed) {
  if (!attendance || !name || !bed) {
    console.error('Para um paciente específico informe: numero nome leito');
    process.exit(1);
  }
  if (!/^\d{6}$/.test(attendance)) {
    console.error('O número de atendimento precisa ter exatamente 6 dígitos.');
    process.exit(1);
  }
  patients = [{ attendanceNumber: attendance, name, bed, admission: new Date() }];
}

initializeApp({ credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))) });
const db = getFirestore();

for (const p of patients) {
  await db.collection('patients').doc(p.attendanceNumber).set({
    attendanceNumber: p.attendanceNumber,
    name: p.name,
    bed: p.bed,
    admissionDate: Timestamp.fromDate(p.admission),
  });
  console.log(`OK: ${p.attendanceNumber} - ${p.name} (leito ${p.bed})`);
}
