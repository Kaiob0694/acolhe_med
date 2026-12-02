# Painel da Enfermagem (tempo real)

Página única (`index.html`) para deixar aberta no computador/TV do posto de enfermagem.
Cada solicitação enviada pelo paciente no app aparece em segundos, com som, e a equipe
marca **Atender** / **Concluir** — o paciente vê o novo status no app.

## Ver funcionando agora (sem configurar nada)

```bash
cd dashboard
python3 -m http.server 8080
# abra http://localhost:8080/?demo=1
```

O modo `?demo=1` usa solicitações de exemplo (inclusive o botão "Simular emergência").

## Colocar em produção

### 1. Firebase (uma vez)
1. Crie um projeto em https://console.firebase.google.com.
2. **Authentication** → ative **E-mail/senha** e **Anônimo** (o app do paciente entra de forma anônima).
3. **Firestore Database** → criar banco (região `southamerica-east1`, São Paulo).
4. Publique as regras e o índice deste repositório:
   ```bash
   npm i -g firebase-tools
   firebase login
   firebase init firestore      # aponte para firestore.rules e firestore.indexes.json
   firebase deploy --only firestore
   ```

### 2. App do paciente (Flutter)
```bash
dart pub global activate flutterfire_cli
flutterfire configure     # gera lib/firebase_options.dart real
flutter pub get
```
Sem esse passo o app continua rodando, mas com dados de teste em memória.

### 3. Contas da enfermagem
1. Firebase → Authentication → Usuários → **Adicionar usuário** (e-mail e senha de cada posto/pessoa).
2. Libere cada conta com `node dashboard/set-nurse.mjs serviceAccount.json email@...`
   (instruções no topo do arquivo).

### 4. Publicar o painel
1. Copie a configuração do app **Web** (Configurações do projeto → Seus apps → Web) para
   `dashboard/firebase-config.js`.
2. Hospede a pasta `dashboard/`: `firebase init hosting` (public = `dashboard`) e `firebase deploy --only hosting`.
3. No computador do posto: abra o endereço, entre com a conta da enfermagem,
   clique em **Som desligado** uma vez (o navegador só libera áudio após um clique) e **Tela cheia**.

## Dicas para o posto
- Use Chrome/Edge atualizado. Desative a suspensão de tela do Windows (o painel também pede "tela sempre acesa").
- Volume do computador alto o suficiente para ser ouvido no corredor.
- Se a conexão cair, aparece uma faixa vermelha "SEM CONEXÃO": nesse caso os pedidos **não** chegam — use a campainha/ronda.
- Alarme de emergência repete a cada 3 s até alguém tocar em **Atender**.
- Tempo de espera fica amarelo após 5 min e vermelho após 10 min (ajuste `WARN_AFTER_S` / `LATE_AFTER_S` em `index.html`).

## Segurança e LGPD
- O painel mostra leito, primeiro nome e o pedido. Só contas marcadas como enfermagem conseguem ler.
- Nunca envie `serviceAccount.json` ao GitHub.
- Dado de saúde é sensível: confirme com o jurídico/DPO do hospital a base legal e o prazo de retenção
  (o painel mostra só as últimas 24 h, mas os documentos ficam no Firestore até serem apagados).
