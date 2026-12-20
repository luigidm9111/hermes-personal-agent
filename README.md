# Hermes Personal Agent

🇮🇹 [Italiano](#-italiano) · 🇬🇧 [English](#-english)

> **Nota / Note:** Repository di **documentazione, architettura, pattern di sicurezza e template di configurazione generalizzati** (blueprint di riferimento, *non* il codice sorgente eseguibile di un runtime agentico). / **Documentation & blueprint repository**: generalized architecture, security patterns, and config templates (*not* an executable agent runtime).

![Architecture](docs/img/architecture.png)

---

## 🇮🇹 Italiano

### Visione
Questo repository raccoglie **architettura, pattern di sicurezza e template di configurazione generalizzati** (non un runtime eseguibile) per gestire un agente personale sempre acceso su un VPS Linux basato su [Hermes Agent](https://hermes-agent.nousresearch.com/docs), resiliente ai guasti dei provider e utilizzabile come motore per più applicazioni tramite **profili Hermes dedicati**, senza toccare il core di Hermes.

### Architettura
```mermaid
flowchart LR
  C[Client / Web app] --> P[Reverse proxy<br/>TLS + token]
  P --> G[Gateway]
  G --> K[Coordinator agent]
  K --> S1[Subagente A]
  K --> S2[Subagente B]
  K --> T[Tool: browser, shell, file, API]
  K <--> M[(Memoria a lungo termine)]
  K <--> SK[Skill]
  CR[Cron] --> G
```
- **Coordinator**: pianifica, delega, verifica i risultati.
- **Subagenti**: task focalizzati in parallelo, con ETA dichiarata.
- **Memoria a lungo termine**: fatti e preferenze persistenti, deduplicati periodicamente.
- **Skill**: procedure riusabili apprese e migliorate nel tempo.
- **Cron**: attività pianificate, ognuna con una propria sessione a cui rispondere.

### Catena di fallback con gate di costo
![Fallback](docs/img/fallback-chain.png)

```mermaid
flowchart LR
  R[Richiesta] --> A[1. Provider in abbonamento]
  A -- quota/errore --> B[2. Secondo provider]
  B -- quota/errore --> X{Gate di spesa}
  X -- approvato --> C[3. Provider a consumo]
  X -- negato --> H[Stop e attesa]
```
Due fallback con fornitori **diversi** evitano il single point of failure; il provider a consumo parte solo dopo un'autorizzazione esplicita.

### Profili per-app e reverse proxy
![Profili](docs/img/per-app-profiles.png)

Un profilo per applicazione (memoria, skill e prompt isolati). L'API di ogni profilo ascolta solo in **loopback**, protetta da chiave; il firewall espone solo HTTPS e il reverse proxy richiede un **token**.

### Principi
1. **Backup verificati con hash**: un backup esiste solo se checksum e leggibilità sono confermati.
2. **Nessuna modifica al core**: solo estensioni (skill, plugin, config) → aggiornamenti senza conflitti.
3. **Delega a subagenti con ETA**: ogni task delegato dichiara tempi e deliverable.
4. **Sicurezza**: loopback, chiavi in variabili d'ambiente, firewall, token, nessun segreto nei repository.
5. **Controllo costi**: abbonamenti prima, consumo solo dietro gate.

### Pattern riusabili
1. **Profilo per app** – isolamento di memoria/prompt/skill: [`examples/app-profile.example.yaml`](examples/app-profile.example.yaml)
2. **Gate di spesa** – il consumo a pagamento richiede approvazione: [`examples/fallback-chain.example.yaml`](examples/fallback-chain.example.yaml)
3. **Memoria verificabile** – backup + hash + test di leggibilità: [`examples/backup-verify.example.sh`](examples/backup-verify.example.sh)
4. **Migrazione sicura** – nuovo host in parallelo, verifica checksum e funzioni, poi switch; il vecchio resta come rollback.
5. **Esposizione protetta** – loopback + proxy con token: [`examples/reverse-proxy.example.conf`](examples/reverse-proxy.example.conf)

Tutti gli snippet sono **inventati/generalizzati**: nessun valore reale.

### Contatti
Per maggiori informazioni scrivere a: [luigidm91@gmail.com](mailto:luigidm91@gmail.com).

### Licenza e disclaimer
Licenza [MIT](LICENSE). Progetto indipendente: **non affiliato né approvato** da Nous Research né da alcun provider di modelli o hosting citato genericamente. I marchi appartengono ai rispettivi proprietari.

---

## 🇬🇧 English

### Vision
This repository collects **generalized architecture, security patterns, and configuration templates** (documentation/blueprint only, not an executable runtime) for running an always-on personal agent on a Linux VPS built on [Hermes Agent](https://hermes-agent.nousresearch.com/docs), resilient to vendor failures and powering multiple applications through **dedicated Hermes profiles**, without modifying Hermes core.

### Architecture
```mermaid
flowchart LR
  C[Client / Web app] --> P[Reverse proxy<br/>TLS + token]
  P --> G[Gateway]
  G --> K[Coordinator agent]
  K --> S1[Subagent A]
  K --> S2[Subagent B]
  K --> T[Tools: browser, shell, files, APIs]
  K <--> M[(Long-term memory)]
  K <--> SK[Skills]
  CR[Cron] --> G
```
- **Coordinator**: plans, delegates, verifies results.
- **Subagents**: focused parallel tasks with a declared ETA.
- **Long-term memory**: persistent facts and preferences, periodically deduplicated.
- **Skills**: reusable procedures that improve over time.
- **Cron**: scheduled jobs, each with its own replyable session.

### Fallback chain with a cost gate
```mermaid
flowchart LR
  R[Request] --> A[1. Subscription provider]
  A -- quota/error --> B[2. Second provider]
  B -- quota/error --> X{Spend gate}
  X -- approved --> C[3. Pay-per-use provider]
  X -- denied --> H[Halt and wait]
```
Two fallbacks from **different** vendors remove the single point of failure; pay-per-use is only reached after explicit authorization.

### Per-app profiles and reverse proxy
One profile per application (isolated memory, skills, prompt). Each profile's API listens on **loopback** only, protected by a key; the firewall exposes HTTPS only and the reverse proxy requires a **token**.

### Principles
1. **Hash-verified backups** – a backup only counts once checksum and readability are confirmed.
2. **No core modifications** – extensions only (skills, plugins, config) → painless upgrades.
3. **Delegation to subagents with ETA** – every delegated task states timing and deliverable.
4. **Security** – loopback, keys in env vars, firewall, tokens, no secrets in repos.
5. **Cost control** – subscriptions first, pay-per-use only behind a gate.

### Reusable patterns
1. **Profile per app** – isolates memory/prompt/skills: [`examples/app-profile.example.yaml`](examples/app-profile.example.yaml)
2. **Spend gate** – paid usage needs approval: [`examples/fallback-chain.example.yaml`](examples/fallback-chain.example.yaml)
3. **Verifiable memory** – backup + hash + readability test: [`examples/backup-verify.example.sh`](examples/backup-verify.example.sh)
4. **Safe migration** – bring up the new host in parallel, verify checksums and functions, then switch; keep the old one as rollback.
5. **Protected exposure** – loopback + token proxy: [`examples/reverse-proxy.example.conf`](examples/reverse-proxy.example.conf)

All snippets are **invented/generalized**: no real values.

### Contact
For more information, please reach out by email: [luigidm91@gmail.com](mailto:luigidm91@gmail.com).

### License and disclaimer
[MIT](LICENSE) licensed. Independent project: **not affiliated with or endorsed by** Nous Research or any model/hosting provider mentioned generically. Trademarks belong to their owners.
