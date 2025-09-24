# Piano di Implementazione IELTS Simulator

## Fase 1: Fondamenta Audio e AI  COMPLETATO

### 1.1 Setup Progetto Base 
- [x] Creazione progetto Xcode SwiftUI
- [x] Integrazione Firebase (AI, Analytics)
- [x] Configurazione GoogleService-Info.plist
- [x] SwiftData per persistenza locale

### 1.2 Audio Pipeline 
- [x] AudioPermissionManager - gestione permessi microfono
- [x] AudioManager - configurazione AVAudioSession (simulator/device)
- [x] RealTimeAudioEngine - cattura e conversione audio
  - AVAudioEngine con mixer node
  - Conversione a 16kHz mono PCM Int16
  - Buffer riutilizzabili per performance
  - Creazione lazy dell'engine dopo session config

### 1.3 Integrazione Gemini AI 
- [x] GeminiLiveWebSocket - connessione WebSocket nativa
  - Endpoint: `wss://generativelanguage.googleapis.com/ws/...`
  - Protocollo bidirezionale con setup message
  - System instruction per IELTS examiner
  - Streaming real-time delle risposte
- [x] ContentView aggiornato con indicatore connessione
- [x] Gestione stato sessione (isRunning, isStarting, isConnected)

---

## Fase 2: Funzionalità IELTS Core = IN CORSO

### 2.1 Struttura Esame IELTS ó PROSSIMO
- [ ] Creare modelli SwiftData per:
  - `IELTSSession` (timestamp, part, score, duration)
  - `IELTSPart` (part number, topic, questions)
  - `Transcript` (timestamp, speaker, text)
- [ ] Implementare le 3 parti dell'esame:
  - **Part 1**: Introduction and Interview (4-5 min)
  - **Part 2**: Long Turn (3-4 min con 1 min preparazione)
  - **Part 3**: Discussion (4-5 min)

### 2.2 Logica Conversazionale ó
- [ ] Timer per ogni parte dell'esame
- [ ] Transizione automatica tra parti
- [ ] Banco domande per ogni part:
  - Part 1: domande su famiglia, lavoro, hobby
  - Part 2: topic cards con bullet points
  - Part 3: domande astratte e di discussione
- [ ] Tracking delle risposte dell'utente

### 2.3 Sistema di Valutazione ó
- [ ] Criteri IELTS:
  - Fluency & Coherence (0-9)
  - Lexical Resource (0-9)
  - Grammatical Range & Accuracy (0-9)
  - Pronunciation (0-9)
- [ ] Integrazione Gemini per scoring automatico
- [ ] Feedback dettagliato post-esame

---

## Fase 3: UI/UX Miglioramenti =Ë PIANIFICATO

### 3.1 Interfaccia Esame
- [ ] Schermata selezione parte (1, 2, 3 o Full Mock)
- [ ] Timer visivo con progress bar
- [ ] Display domanda corrente
- [ ] Indicatore stato (Listening, Speaking, Thinking)
- [ ] Topic card per Part 2 con 1 min countdown

### 3.2 Storico e Analytics
- [ ] Lista sessioni passate
- [ ] Dettaglio sessione con:
  - Transcript completo
  - Score breakdown per criterio
  - Grafici di progresso nel tempo
- [ ] Export transcript (PDF/TXT)

### 3.3 Impostazioni
- [ ] Selezione modello Gemini (2.5-flash, 2.5-pro)
- [ ] Livello difficoltà (Band 5-6, 6-7, 7-8, 8-9)
- [ ] Accento esaminatore (UK, US, AUS)
- [ ] Durata personalizzata parti

---

## Fase 4: Ottimizzazioni e Produzione =. FUTURO

### 4.1 Performance
- [ ] Caching risposte comuni
- [ ] Ottimizzazione dimensione buffer audio
- [ ] Gestione errori network con retry
- [ ] Offline mode (solo transcript, no AI)

### 4.2 Sicurezza
- [ ] API key in backend invece che client
- [ ] Firebase App Check implementation
- [ ] Cifratura transcript locali

### 4.3 Features Avanzate
- [ ] Text-to-Speech per feedback vocale
- [ ] Analisi pronunciation con feedback specifico
- [ ] Vocabulary suggestions based on CEFR level
- [ ] Practice mode vs Exam mode

---

## Note Tecniche Attuali

### Architettura Implementata
```
User Input (mic)
  ’ AudioPermissionManager (permessi)
  ’ AudioManager (session config)
  ’ RealTimeAudioEngine (capture & convert to 16kHz PCM)
  ’ GeminiLiveWebSocket (WebSocket streaming)
  ’ Gemini 2.5 Flash (AI processing)
  ’ UI update (streaming text)
```

### Formati Audio
- Input: hardware dependent (auto-detected)
- Processing: 16kHz, mono, PCM Int16 interleaved
- Chunk size: 8192 bytes (~0.25 sec @ 16kHz)

### Modelli AI
- Attuale: `gemini-2.5-flash` (veloce, economico)
- Futuro: `gemini-2.5-pro` (più accurato per scoring)

### Limitazioni Attuali
- WebSocket diretto al client (da spostare a backend per produzione)
- No persistenza sessioni (solo in-memory)
- No scoring automatico
- UI minimale

---

## Priorità Immediate

1. **NEXT**: Implementare modelli SwiftData per sessioni IELTS
2. Creare banco domande Part 1
3. Aggiungere timer e transizioni tra parti
4. Implementare sistema scoring base
5. Migliorare UI con schermate dedicate per ogni parte