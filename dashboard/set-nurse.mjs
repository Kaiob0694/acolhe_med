// Marca uma conta do Firebase Authentication como "enfermagem".
// Só contas com essa marca leem todas as solicitações e mudam o status.
//
// Uso (no computador do administrador, uma vez por conta):
//   1. Console do Firebase > Configurações do projeto > Contas de serviço >
//      "Gerar nova chave privada" -> salve como serviceAccount.json (NUNCA envie ao GitHub).
//   2. npm install firebase-admin
//   3. node dashboard/set-nurse.mjs serviceAccount.json enfermagem@seu-hospital.com
//
// Depois, a pessoa precisa sair e entrar de novo no painel.

import { readFileSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const [keyPath, email] = process.argv.slice(2);
if (!keyPath || !email) {
  console.error('Uso: node dashboard/set-nurse.mjs <serviceAccount.json> <email>');
  process.exit(1);
}

initializeApp({ credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))) });
const user = await getAuth().getUserByEmail(email);
await getAuth().setCustomUserClaims(user.uid, { nurse: true });
console.log(`OK: ${email} agora tem acesso de enfermagem.`);
