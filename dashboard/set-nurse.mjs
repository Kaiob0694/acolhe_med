// Cadastra ou atualiza uma conta de enfermagem: marca como "enfermagem" e grava o NOME da pessoa.
// Só contas com essa marca leem todas as solicitações e mudam o status. O nome é o que o painel
// registra em cada pedido que a pessoa aceita ("Atender").
//
// Uso (no computador do administrador, uma vez por pessoa):
//   1. Console do Firebase > Configurações do projeto > Contas de serviço >
//      "Gerar nova chave privada" -> salve como serviceAccount.json (NUNCA envie ao GitHub).
//   2. npm install firebase-admin
//   3a. Conta nova (cria com a senha inicial informada, mínimo 6 caracteres):
//         node dashboard/set-nurse.mjs serviceAccount.json carla@seu-hospital.com "Carla Souza" senha-inicial
//   3b. Conta que já existe (só marca como enfermagem e grava/atualiza o nome):
//         node dashboard/set-nurse.mjs serviceAccount.json carla@seu-hospital.com "Carla Souza"
//
// Depois, a pessoa precisa sair e entrar de novo no painel (o nome vem no login).

import { readFileSync } from 'node:fs';
import { initializeApp, cert } from 'firebase-admin/app';
import { getAuth } from 'firebase-admin/auth';

const [keyPath, email, rawName, password] = process.argv.slice(2);
if (!keyPath || !email) {
  console.error('Uso: node dashboard/set-nurse.mjs <serviceAccount.json> <email> "<Nome da enfermeira>" [senha-inicial]');
  process.exit(1);
}
const name = rawName?.trim();

initializeApp({ credential: cert(JSON.parse(readFileSync(keyPath, 'utf8'))) });
const auth = getAuth();

let user;
try {
  user = await auth.getUserByEmail(email);
} catch (e) {
  if (e.code !== 'auth/user-not-found') throw e;
  if (!password || password.length < 6) {
    console.error('Essa conta ainda não existe. Informe uma senha inicial (mínimo 6 caracteres) como 4º argumento para criá-la.');
    process.exit(1);
  }
  user = await auth.createUser({ email, password, displayName: name || undefined });
  console.log(`Conta criada: ${email}`);
}

if (name && user.displayName !== name) await auth.updateUser(user.uid, { displayName: name });
await auth.setCustomUserClaims(user.uid, { nurse: true });

console.log(`OK: ${name || email} agora tem acesso de enfermagem.`);
if (!name) {
  console.warn('Atenção: sem nome, o painel vai registrar o e-mail nos pedidos aceitos. Rode de novo com o nome entre aspas.');
}
