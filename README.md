# Aluno

Miguel Antonio Mota Gonçalves

---

# LocalVault

Aplicativo Flutter desenvolvido para a **Aula 13 — Armazenamento Local** do curso de Desenvolvimento Mobile (SENAC).

---

## Descrição

O **LocalVault** demonstra três estratégias de persistência local em Flutter:

- **SharedPreferences** para preferências simples do usuário
- **Hive** para armazenar objetos estruturados (perfil do usuário)
- **flutter_secure_storage** para dados sensíveis (token de autenticação)
- **MigrationService** (bônus) para migração de dados entre versões do app

---

## Fotos

<img width="397" height="857" alt="image" src="https://github.com/user-attachments/assets/7e0fb352-0242-4c89-9f2f-d69448c6fb2c" />
<img width="385" height="853" alt="image" src="https://github.com/user-attachments/assets/9e0b012a-0a3f-4967-bef1-b920891580e1" />
<img width="384" height="842" alt="image" src="https://github.com/user-attachments/assets/11d9898e-b990-404d-9c16-1b9fe4199917" />


---
## Por que SharedPreferences para configurações?

SharedPreferences é ideal para dados simples de chave-valor como toggles e seleções. Configurações como modo escuro, idioma e notificações são primitivos (`bool`, `String`) que não precisam de estrutura relacional nem de segurança especial. A API é direta, a performance é alta e o overhead de setup é mínimo — exatamente o que se precisa para preferências de UI.

## Por que Hive para o perfil do usuário?

O perfil do usuário é um objeto estruturado com múltiplos campos (`name`, `email`, `registrationDate`, `score`). O Hive permite salvar esse objeto diretamente usando `TypeAdapter`, sem necessidade de serialização manual para JSON ou SQL. É mais rápido que SQLite para leitura/escrita de objetos e não requer dependências nativas, mantendo o app leve.

## Por que flutter_secure_storage para o token?

Tokens de autenticação são dados sensíveis. O `flutter_secure_storage` utiliza o **Keychain** no iOS e o **Keystore** com `EncryptedSharedPreferences` no Android — ambos fornecidos pelo próprio sistema operacional, com criptografia de hardware quando disponível. Guardar um token em `SharedPreferences` comum expõe o dado em texto puro no armazenamento do dispositivo, o que viola boas práticas de segurança.

---

## Como rodar o projeto

```bash
# 1. Clone o repositório
git clone https://github.com/<seu-usuario>/local_vault.git
cd local_vault

# 2. Instale as dependências
flutter pub get

# 3. Rode o app
flutter run
```

> **Nota:** O arquivo `user_profile.g.dart` já está incluído no repositório (gerado manualmente). Se quiser regenerar via `build_runner`:
> ```bash
> flutter pub run build_runner build --delete-conflicting-outputs
> ```

---

## Estrutura do projeto

```
lib/
├── main.dart
├── models/
│   ├── user_profile.dart        # HiveObject com @HiveType/@HiveField
│   └── user_profile.g.dart      # TypeAdapter gerado
├── services/
│   ├── settings_service.dart    # SharedPreferences + ChangeNotifier
│   ├── storage_service.dart     # flutter_secure_storage
│   └── migration_service.dart   # Migração v1 → v2 (bônus)
└── screens/
    ├── home_screen.dart
    ├── settings_screen.dart     # Preferências + Token seguro
    └── profile_screen.dart      # Perfil com Hive + LGPD
```

---

## Reflexão — LGPD

**Se este app fosse publicado na Play Store, quais dados ele estaria coletando e armazenando?**

O LocalVault armazenaria localmente: nome, e-mail e pontuação do usuário (Hive), preferências de UI (SharedPreferences) e um token de autenticação (Secure Storage). Nenhum dado é enviado a servidores externos nesta versão.

**Como garantir que o usuário está ciente e pode excluir seus dados?**

1. **Transparência:** Exibir na primeira abertura quais dados são armazenados e por quê.
2. **Consentimento explícito:** Solicitar aceite do usuário antes de gravar qualquer dado de perfil.
3. **Direito ao esquecimento:** O botão "Excluir dados" na tela de perfil remove permanentemente o `HiveBox` do usuário — já implementado.
4. **Minimização:** O app coleta apenas os dados estritamente necessários para seu funcionamento.
5. **Expiração:** Tokens devem ter validade e ser removidos automaticamente após o prazo — a ser implementado em versão futura com expiração registrada no `SharedPreferences`.

---

## Critérios de avaliação atendidos

| Critério | Status |
|---|---|
| SharedPreferences (lê/grava entre sessões) | ✅ |
| Hive com TypeAdapter funcional | ✅ |
| flutter_secure_storage | ✅ |
| Qualidade e organização do código | ✅ |
| README com escolhas de persistência | ✅ |
| Migração de dados (bônus +5%) | ✅ |
